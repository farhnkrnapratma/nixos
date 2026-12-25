#!/usr/bin/env bun
// SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
//
// SPDX-License-Identifier: MIT OR Apache-2.0

// Checks a release tag against the release standard before anything is published:
// signed annotated tag, zero-based version one step after the previous release,
// a later calendar day (Asia/Jakarta) than the previous release unless it is a hotfix,
// and a dated CHANGELOG.md section whose body becomes the release notes.
//
// Usage: bun release-gate.ts [tag] [--notes release-notes.md]   (tag defaults to $CIRCLE_TAG)

import { spawnSync } from "node:child_process";
import { existsSync, readFileSync, writeFileSync } from "node:fs";

const LABELS = ["alpha", "beta", "rc"] as const;
type Label = (typeof LABELS)[number];
export type Version = { minor: number; patch: number; pre?: { label: Label; n: number } };

export function parseVersion(tag: string): Version | null {
  const m = /^v?0\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:-(alpha|beta|rc)\.([1-9]\d*))?$/.exec(tag);
  if (!m) return null;
  const v: Version = { minor: Number(m[1]), patch: Number(m[2]) };
  if (m[3]) v.pre = { label: m[3] as Label, n: Number(m[4]) };
  return v;
}

export function format(v: Version): string {
  return `0.${v.minor}.${v.patch}${v.pre ? `-${v.pre.label}.${v.pre.n}` : ""}`;
}

export function compare(a: Version, b: Version): number {
  const rank = (v: Version) => (v.pre ? LABELS.indexOf(v.pre.label) : LABELS.length);
  return a.minor - b.minor || a.patch - b.patch || rank(a) - rank(b) || (a.pre?.n ?? 0) - (b.pre?.n ?? 0);
}

// Exactly one step: alpha.N → alpha.N+1 | beta.1, beta.N → beta.N+1 | rc.1, rc.N → rc.N+1 | final,
// final 0.y.z → 0.y.(z+1) or 0.(y+1).0, as a final or as the first pre-release (label.1).
export function isNextStep(prev: Version, next: Version): boolean {
  const same = prev.minor === next.minor && prev.patch === next.patch;
  if (prev.pre) {
    const i = LABELS.indexOf(prev.pre.label);
    if (!same) return false;
    if (!next.pre) return prev.pre.label === "rc";
    if (next.pre.label === prev.pre.label) return next.pre.n === prev.pre.n + 1;
    return LABELS.indexOf(next.pre.label) === i + 1 && next.pre.n === 1;
  }
  const bump =
    (next.minor === prev.minor && next.patch === prev.patch + 1) ||
    (next.minor === prev.minor + 1 && next.patch === 0);
  return bump && (!next.pre || next.pre.n === 1);
}

export function jakartaDate(unixSeconds: number): string {
  // en-CA formats as YYYY-MM-DD
  return new Date(unixSeconds * 1000).toLocaleDateString("en-CA", { timeZone: "Asia/Jakarta" });
}

export function changelogSection(text: string, version: string): { date: string; body: string } | null {
  const lines = text.split("\n");
  const esc = version.replace(/[.]/g, "\\.");
  const head = new RegExp(`^## \\[${esc}\\] - (\\d{4}-\\d{2}-\\d{2})\\s*$`);
  const start = lines.findIndex((l) => head.test(l));
  if (start < 0) return null;
  const end = lines.findIndex((l, i) => i > start && /^## /.test(l));
  const body = lines.slice(start + 1, end < 0 ? undefined : end).join("\n").replace(/\n\[[^\]]+\]: .*$/gm, "").trim();
  return { date: head.exec(lines[start])![1], body };
}

export function isHotfix(tagSubject: string, commitMessage: string): boolean {
  return /^hotfix:/.test(tagSubject) && /\bhotfix\//.test(commitMessage);
}

function git(...args: string[]): string {
  const r = spawnSync("git", args, { encoding: "utf8" });
  if (r.status !== 0) throw new Error(`git ${args.join(" ")}: ${r.stderr.trim()}`);
  return r.stdout.trim();
}

const tagMeta = (ref: string) =>
  git("for-each-ref", "--format=%(taggerdate:unix)%00%(contents:subject)", `refs/tags/${ref}`).split("\0");

function checkSignature(tag: string): string[] {
  const errors: string[] = [];
  if (git("cat-file", "-t", tag) !== "tag") errors.push(`${tag} is a lightweight tag; use git tag -s`);
  if (existsSync("KEYS")) spawnSync("gpg", ["--batch", "--quiet", "--import", "KEYS"], { stdio: "ignore" });
  else errors.push("KEYS (the public signing key) is missing from the repository");
  if (spawnSync("git", ["verify-tag", tag], { stdio: "ignore" }).status !== 0)
    errors.push(`${tag} has no good signature from a key in KEYS`);
  return errors;
}

function previousRelease(tag: string): { t: string; v: Version } | undefined {
  return git("tag", "--list", "v0.*")
    .split("\n")
    .flatMap((t) => {
      const v = parseVersion(t);
      return v && t !== tag ? [{ t, v }] : [];
    })
    .sort((a, b) => compare(a.v, b.v))
    .at(-1);
}

function checkOrder(tag: string, version: Version, day: string, subject: string): string[] {
  const prev = previousRelease(tag);
  if (!prev)
    return format(version) === "0.1.0-alpha.1" ? [] : [`the first release must be v0.1.0-alpha.1, not ${tag}`];
  const errors: string[] = [];
  if (compare(version, prev.v) <= 0) errors.push(`${tag} is not newer than ${prev.t}`);
  else if (!isNextStep(prev.v, version)) errors.push(`${tag} is more than one step after ${prev.t}`);
  const prevDay = jakartaDate(Number(tagMeta(prev.t)[0]));
  const hotfix = isHotfix(subject, git("log", "-1", "--format=%B", `${tag}^{commit}`));
  if (prevDay >= day && !hotfix)
    errors.push(`${tag} (${day}) must be on a later day than ${prev.t} (${prevDay}), Asia/Jakarta; hotfixes are exempt`);
  return errors;
}

function checkChangelog(version: Version, day: string, notesPath?: string): string[] {
  const changelog = existsSync("CHANGELOG.md") ? readFileSync("CHANGELOG.md", "utf8") : "";
  const section = changelogSection(changelog, format(version));
  if (!section) return [`CHANGELOG.md has no "## [${format(version)}] - ${day}" section`];
  const errors: string[] = [];
  if (section.date !== day) errors.push(`CHANGELOG.md dates ${format(version)} ${section.date}, the tag is ${day}`);
  if (!section.body) errors.push(`CHANGELOG.md section for ${format(version)} is empty`);
  if (notesPath) writeFileSync(notesPath, `${section.body}\n`);
  return errors;
}

export function main(argv: string[] = process.argv.slice(2)): string[] {
  const args = [...argv];
  const notesAt = args.indexOf("--notes");
  const notesPath = notesAt >= 0 ? args.splice(notesAt, 2)[1] : undefined;
  const tag = args[0] ?? process.env.CIRCLE_TAG ?? "";
  const version = parseVersion(tag);
  if (!version || !tag.startsWith("v")) return [`${tag || "(no tag)"}: not a v0.y.z[-alpha|beta|rc.N] tag`];
  const [when, subject] = tagMeta(tag);
  const day = jakartaDate(Number(when));
  return [...checkSignature(tag), ...checkOrder(tag, version, day, subject), ...checkChangelog(version, day, notesPath)];
}

if (import.meta.main) {
  const errors = main();
  for (const e of errors) console.error(`release-gate: ${e}`);
  if (errors.length) process.exit(1);
  console.log("release-gate: ok");
}
