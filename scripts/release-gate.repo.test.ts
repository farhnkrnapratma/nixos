// SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
//
// SPDX-License-Identifier: MIT OR Apache-2.0

import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterAll, afterEach, beforeAll, describe, expect, test } from "bun:test";
import { main } from "./release-gate.ts";

const saved = {
  cwd: process.cwd(),
  GNUPGHOME: process.env.GNUPGHOME,
  GIT_CONFIG_GLOBAL: process.env.GIT_CONFIG_GLOBAL,
  GIT_CONFIG_NOSYSTEM: process.env.GIT_CONFIG_NOSYSTEM,
};
const home = mkdtempSync(join(tmpdir(), "release-gate-gnupg-"));
const repos: string[] = [];
let key = "";

function run(cmd: string, args: string[], env: Record<string, string> = {}): string {
  const r = spawnSync(cmd, args, { encoding: "utf8", env: { ...process.env, ...env } });
  if (r.status !== 0) throw new Error(`${cmd} ${args.join(" ")}: ${r.stderr}`);
  return r.stdout.trim();
}

function restore(name: "GNUPGHOME" | "GIT_CONFIG_GLOBAL" | "GIT_CONFIG_NOSYSTEM") {
  if (saved[name] === undefined) delete process.env[name];
  else process.env[name] = saved[name];
}

function section(version: string, date: string): string {
  return `## [${version}] - ${date}\n\n### Added\n\n- Item for ${version}.\n`;
}

function repo(changelog: string, withKeys = true): string {
  const dir = mkdtempSync(join(tmpdir(), "release-gate-repo-"));
  repos.push(dir);
  process.chdir(dir);
  run("git", ["init", "-q", "-b", "main"]);
  run("git", ["config", "user.name", "Gate Test"]);
  run("git", ["config", "user.email", "gate@example.invalid"]);
  run("git", ["config", "user.signingkey", key]);
  run("git", ["config", "commit.gpgsign", "false"]);
  writeFileSync("CHANGELOG.md", `# Changelog\n\n## [Unreleased]\n\n${changelog}`);
  if (withKeys) writeFileSync("KEYS", run("gpg", ["--batch", "--armor", "--export", key]));
  commit("chore: start");
  return dir;
}

function commit(message: string) {
  run("git", ["add", "-A"]);
  run("git", ["commit", "-q", "--allow-empty", "-m", message]);
}

function tag(
  name: string,
  date: string,
  kind: "signed" | "annotated" | "lightweight" = "signed",
  message = `chore(release): ${name.slice(1)}`,
) {
  const env = { GIT_COMMITTER_DATE: date };
  if (kind === "lightweight") run("git", ["tag", name], env);
  else run("git", ["tag", kind === "signed" ? "-s" : "-a", name, "-m", message], env);
}

beforeAll(() => {
  process.env.GNUPGHOME = home;
  process.env.GIT_CONFIG_GLOBAL = "/dev/null";
  process.env.GIT_CONFIG_NOSYSTEM = "1";
  run("gpg", [
    "--batch",
    "--quiet",
    "--passphrase",
    "",
    "--quick-gen-key",
    "Gate Test <gate@example.invalid>",
    "ed25519",
    "sign",
    "never",
  ]);
  key =
    run("gpg", ["--batch", "--list-keys", "--with-colons"])
      .split("\n")
      .find((line) => line.startsWith("fpr"))
      ?.split(":")[9] ?? "";
});

afterEach(() => process.chdir(saved.cwd));

afterAll(() => {
  process.chdir(saved.cwd);
  for (const dir of repos) rmSync(dir, { recursive: true, force: true });
  rmSync(home, { recursive: true, force: true });
  restore("GNUPGHOME");
  restore("GIT_CONFIG_GLOBAL");
  restore("GIT_CONFIG_NOSYSTEM");
});

describe("release gate on a real repository", () => {
  test.serial("passes the first signed release and writes its notes", () => {
    const dir = repo(section("0.1.0-alpha.1", "2026-12-25"));
    tag("v0.1.0-alpha.1", "2026-12-25T10:00:00+07:00");
    expect(main(["v0.1.0-alpha.1", "--notes", "notes.md"])).toEqual([]);
    expect(readFileSync(join(dir, "notes.md"), "utf8")).toBe("### Added\n\n- Item for 0.1.0-alpha.1.\n");
  });

  test.serial("rejects a tag that is not a zero-based version", () => {
    repo(section("0.1.0-alpha.1", "2026-12-25"));
    expect(main(["v2026.12.25.1"])).toEqual(["v2026.12.25.1: not a v0.y.z[-alpha|beta|rc.N] tag"]);
    expect(main([])).toEqual(["(no tag): not a v0.y.z[-alpha|beta|rc.N] tag"]);
  });

  test.serial("requires the first release to be v0.1.0-alpha.1", () => {
    repo(section("0.1.0-alpha.2", "2026-12-25"));
    tag("v0.1.0-alpha.2", "2026-12-25T10:00:00+07:00");
    expect(main(["v0.1.0-alpha.2"])).toEqual(["the first release must be v0.1.0-alpha.1, not v0.1.0-alpha.2"]);
  });

  test.serial("rejects lightweight and unsigned tags", () => {
    repo(section("0.1.0-alpha.1", "2026-12-25"));
    tag("v0.1.0-alpha.1", "2026-12-25T10:00:00+07:00", "lightweight");
    expect(main(["v0.1.0-alpha.1"])).toContain("v0.1.0-alpha.1 is a lightweight tag; use git tag -s");
    run("git", ["tag", "-d", "v0.1.0-alpha.1"]);
    tag("v0.1.0-alpha.1", "2026-12-25T10:00:00+07:00", "annotated");
    expect(main(["v0.1.0-alpha.1"])).toEqual(["v0.1.0-alpha.1 has no good signature from a key in KEYS"]);
  });

  test.serial("requires KEYS in the repository", () => {
    repo(section("0.1.0-alpha.1", "2026-12-25"), false);
    tag("v0.1.0-alpha.1", "2026-12-25T10:00:00+07:00");
    expect(main(["v0.1.0-alpha.1"])).toEqual(["KEYS (the public signing key) is missing from the repository"]);
  });

  test.serial("allows exactly one version step after the previous release", () => {
    repo(section("0.1.0-alpha.3", "2026-12-26") + section("0.1.0-alpha.1", "2026-12-25"));
    tag("v0.1.0-alpha.1", "2026-12-25T10:00:00+07:00");
    commit("feat: next");
    tag("v0.1.0-alpha.3", "2026-12-26T10:00:00+07:00");
    expect(main(["v0.1.0-alpha.3"])).toEqual(["v0.1.0-alpha.3 is more than one step after v0.1.0-alpha.1"]);
  });

  test.serial("never accepts a 1.x release and moves from 0.9.4 to 0.10.0", () => {
    repo(section("1.0.0", "2026-12-26") + section("0.10.0", "2026-12-26") + section("0.9.4", "2026-12-25"));
    tag("v0.9.4", "2026-12-25T10:00:00+07:00");
    commit("feat: next");
    tag("v1.0.0", "2026-12-26T10:00:00+07:00");
    expect(main(["v1.0.0"])).toEqual(["v1.0.0: not a v0.y.z[-alpha|beta|rc.N] tag"]);
    run("git", ["tag", "-d", "v1.0.0"]);
    tag("v1.0.0-alpha.1", "2026-12-26T10:00:00+07:00");
    expect(main(["v1.0.0-alpha.1"])).toEqual(["v1.0.0-alpha.1: not a v0.y.z[-alpha|beta|rc.N] tag"]);
    run("git", ["tag", "-d", "v1.0.0-alpha.1"]);
    tag("v0.10.0", "2026-12-26T10:00:00+07:00");
    expect(main(["v0.10.0"])).toEqual([]);
  });

  test.serial("rejects a tag older than the previous release", () => {
    repo(section("0.1.0-alpha.1", "2026-12-26"));
    tag("v0.1.0-alpha.2", "2026-12-25T10:00:00+07:00");
    commit("fix: later");
    tag("v0.1.0-alpha.1", "2026-12-26T10:00:00+07:00");
    expect(main(["v0.1.0-alpha.1"])).toEqual(["v0.1.0-alpha.1 is not newer than v0.1.0-alpha.2"]);
  });

  test.serial("requires a later Jakarta day unless the release is a hotfix", () => {
    repo(section("0.1.0-alpha.2", "2026-12-25") + section("0.1.0-alpha.1", "2026-12-25"));
    tag("v0.1.0-alpha.1", "2026-12-25T10:00:00+07:00");
    commit("fix: same day");
    tag("v0.1.0-alpha.2", "2026-12-25T23:59:00+07:00");
    expect(main(["v0.1.0-alpha.2"])).toEqual([
      "v0.1.0-alpha.2 (2026-12-25) must be on a later day than v0.1.0-alpha.1 (2026-12-25), Asia/Jakarta; hotfixes are exempt",
    ]);
    run("git", ["tag", "-d", "v0.1.0-alpha.2"]);
    commit("Merge branch 'hotfix/broken-feed'");
    tag("v0.1.0-alpha.2", "2026-12-25T23:59:00+07:00", "signed", "hotfix: 0.1.0-alpha.2");
    expect(main(["v0.1.0-alpha.2"])).toEqual([]);
  });

  test.serial("requires a dated, non-empty changelog section", () => {
    repo("");
    tag("v0.1.0-alpha.1", "2026-12-25T10:00:00+07:00");
    expect(main(["v0.1.0-alpha.1"])).toEqual(['CHANGELOG.md has no "## [0.1.0-alpha.1] - 2026-12-25" section']);
    repo("## [0.1.0-alpha.1] - 2026-12-24\n\n### Added\n\n- Early.\n");
    tag("v0.1.0-alpha.1", "2026-12-25T10:00:00+07:00");
    expect(main(["v0.1.0-alpha.1"])).toEqual(["CHANGELOG.md dates 0.1.0-alpha.1 2026-12-24, the tag is 2026-12-25"]);
    repo("## [0.1.0-alpha.1] - 2026-12-25\n");
    tag("v0.1.0-alpha.1", "2026-12-25T10:00:00+07:00");
    expect(main(["v0.1.0-alpha.1"])).toEqual(["CHANGELOG.md section for 0.1.0-alpha.1 is empty"]);
  });

  test.serial("picks the newest of several earlier releases", () => {
    repo(
      section("0.1.0-alpha.3", "2026-12-27") +
        section("0.1.0-alpha.2", "2026-12-26") +
        section("0.1.0-alpha.1", "2026-12-25"),
    );
    tag("v0.1.0-alpha.2", "2026-12-26T10:00:00+07:00");
    tag("v0.1.0-alpha.1", "2026-12-25T10:00:00+07:00");
    commit("feat: next");
    tag("v0.1.0-alpha.3", "2026-12-27T10:00:00+07:00");
    expect(main(["v0.1.0-alpha.3"])).toEqual([]);
  });
});
