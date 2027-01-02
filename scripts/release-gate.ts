#!/usr/bin/env bun
// SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
//
// SPDX-License-Identifier: MIT OR Apache-2.0

// Checks a release tag against the release standard before anything is published:
// signed annotated tag, SemVer version one step after the previous release,
// pre-releases dated with the tag's calendar day (v0.y.z-alpha.YYYYMMDD.N, Asia/Jakarta),
// final releases on a later day than the previous release unless they are a hotfix,
// and a dated CHANGELOG.md section whose body becomes the release notes.
//
// Usage: bun release-gate.ts [tag] [--notes release-notes.md]   (tag defaults to $CIRCLE_TAG)

import { spawnSync } from "node:child_process";
import { existsSync, readFileSync, writeFileSync } from "node:fs";

const LABELS = ["alpha", "beta", "rc"] as const;
type Label = (typeof LABELS)[number];
// date is the pre-release's calendar day as YYYYMMDD.
export type Version = { major: number; minor: number; patch: number; pre?: { label: Label; date: string; n: number } };

export function isCalendarDate(yyyymmdd: string): boolean {
  const [y, m, d] = [yyyymmdd.slice(0, 4), yyyymmdd.slice(4, 6), yyyymmdd.slice(6)].map(Number);
  const t = new Date(Date.UTC(y, m - 1, d));
  return t.getUTCFullYear() === y && t.getUTCMonth() === m - 1 && t.getUTCDate() === d;
}

export function parseVersion(tag: string): Version | null {
  const m = /^v?(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:-(alpha|beta|rc)\.([1-9]\d{7})\.([1-9]\d*))?$/.exec(tag);
  if (!m || (m[5] && !isCalendarDate(m[5]))) return null;
  const v: Version = { major: Number(m[1]), minor: Number(m[2]), patch: Number(m[3]) };
  if (m[4]) v.pre = { label: m[4] as Label, date: m[5], n: Number(m[6]) };
  return v;
}

export function format(v: Version): string {
  return `${v.major}.${v.minor}.${v.patch}${v.pre ? `-${v.pre.label}.${v.pre.date}.${v.pre.n}` : ""}`;
}

export function compare(a: Version, b: Version): number {
  const rank = (v: Version) => (v.pre ? LABELS.indexOf(v.pre.label) : LABELS.length);
  const day = (v: Version) => Number(v.pre?.date ?? 0);
  return (
    a.major - b.major ||
    a.minor - b.minor ||
    a.patch - b.patch ||
    rank(a) - rank(b) ||
    day(a) - day(b) ||
    (a.pre?.n ?? 0) - (b.pre?.n ?? 0)
  );
}

// Exactly one step. Same label: a later day restarts at N=1, the same day takes N+1, an earlier day is refused.
// alpha → beta → rc → final, one label at a time; a new label starts at its own day with N=1.
// final x.y.z → x.y.(z+1), x.(y+1).0 or (x+1).0.0, as a final or as a first pre-release (label.YYYYMMDD.1).
export function isNextStep(prev: Version, next: Version): boolean {
  const same = prev.major === next.major && prev.minor === next.minor && prev.patch === next.patch;
  if (prev.pre) {
    const i = LABELS.indexOf(prev.pre.label);
    if (!same) return false;
    if (!next.pre) return prev.pre.label === "rc";
    if (next.pre.date < prev.pre.date) return false;
    if (next.pre.label === prev.pre.label)
      return next.pre.date === prev.pre.date ? next.pre.n === prev.pre.n + 1 : next.pre.n === 1;
    return LABELS.indexOf(next.pre.label) === i + 1 && next.pre.n === 1;
  }
  const bump =
    (next.major === prev.major && next.minor === prev.minor && next.patch === prev.patch + 1) ||
    (next.major === prev.major && next.minor === prev.minor + 1 && next.patch === 0) ||
    (next.major === prev.major + 1 && next.minor === 0 && next.patch === 0);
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
  return git("tag", "--list", "v*")
    .split("\n")
    .flatMap((t) => {
      const v = parseVersion(t);
      return v && t !== tag ? [{ t, v }] : [];
    })
    .sort((a, b) => compare(a.v, b.v))
    .at(-1);
}

function checkOrder(tag: string, version: Version, day: string, subject: string): string[] {
  const errors: string[] = [];
  const compact = day.replaceAll("-", "");
  if (version.pre && version.pre.date !== compact)
    errors.push(`${tag} is dated ${version.pre.date}, but it was tagged on ${compact} (Asia/Jakarta)`);
  const prev = previousRelease(tag);
  if (!prev) {
    const first = version.pre?.label === "alpha" && version.major === 0 && version.minor === 1 && version.patch === 0 && version.pre.n === 1;
    if (!first) errors.push(`the first release must be v0.1.0-alpha.YYYYMMDD.1, not ${tag}`);
    return errors;
  }
  if (compare(version, prev.v) <= 0) errors.push(`${tag} is not newer than ${prev.t}`);
  else if (!isNextStep(prev.v, version)) errors.push(`${tag} is more than one step after ${prev.t}`);
  if (version.pre) return errors; // pre-releases may follow on the same day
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
  if (!version || !tag.startsWith("v")) return [`${tag || "(no tag)"}: not a vX.Y.Z[-alpha|beta|rc.YYYYMMDD.N] tag`];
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
