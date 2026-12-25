// SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
//
// SPDX-License-Identifier: MIT OR Apache-2.0

import { expect, test } from "bun:test";
import { changelogSection, compare, isHotfix, isNextStep, jakartaDate, parseVersion } from "./release-gate.ts";

const v = (s: string) => parseVersion(s)!;

test("parses only zero-based dotted versions", () => {
  expect(v("v0.1.0-alpha.1")).toEqual({ minor: 1, patch: 0, pre: { label: "alpha", n: 1 } });
  for (const bad of ["v1.0.0", "v1.0.0-alpha.1", "v2.3.4", "v0.1.0-alpha1", "v0.1.0-alpha.0", "v2026.12.22.4", "v0.01.0", "v0.1.0-dev.1"])
    expect(parseVersion(bad)).toBeNull();
});

test("orders alpha < beta < rc < final, numerically", () => {
  const sorted = ["0.1.0", "0.1.0-alpha.10", "0.1.0-rc.1", "0.1.0-alpha.2", "0.1.0-beta.1", "0.1.1-alpha.1"]
    .map(v)
    .sort(compare);
  expect(sorted).toEqual(["0.1.0-alpha.2", "0.1.0-alpha.10", "0.1.0-beta.1", "0.1.0-rc.1", "0.1.0", "0.1.1-alpha.1"].map(v));
});

test("allows exactly one step", () => {
  const ok = [
    ["0.1.0-alpha.1", "0.1.0-alpha.2"],
    ["0.1.0-alpha.9", "0.1.0-beta.1"],
    ["0.1.0-beta.3", "0.1.0-rc.1"],
    ["0.1.0-rc.2", "0.1.0"],
    ["0.1.0", "0.1.1"],
    ["0.1.0", "0.2.0-alpha.1"],
    ["0.1.3", "0.2.0"],
    ["0.9.4", "0.10.0"],
  ];
  const bad = [
    ["0.1.0-alpha.1", "0.1.0-alpha.3"],
    ["0.1.0-alpha.4", "0.1.0-rc.1"],
    ["0.1.0-beta.1", "0.1.0"],
    ["0.1.0-alpha.2", "0.1.1-alpha.1"],
    ["0.1.0", "0.1.2"],
    ["0.1.0", "0.2.1"],
    ["0.1.0", "0.2.0-beta.2"],
  ];
  for (const [a, b] of ok) expect(isNextStep(v(a), v(b))).toBe(true);
  for (const [a, b] of bad) expect(isNextStep(v(a), v(b))).toBe(false);
});

test("dates are calendar days in Asia/Jakarta", () => {
  expect(jakartaDate(Date.UTC(2026, 11, 24, 16, 59) / 1000)).toBe("2026-12-24"); // 23:59 WIB
  expect(jakartaDate(Date.UTC(2026, 11, 24, 17, 0) / 1000)).toBe("2026-12-25"); // 00:00 WIB
});

test("reads the dated changelog section without link references", () => {
  const text = [
    "# Changelog",
    "## [Unreleased]",
    "## [0.1.0-alpha.2] - 2026-12-26",
    "### Fixed",
    "- b",
    "## [0.1.0-alpha.1] - 2026-12-25",
    "### Added",
    "- a",
    "",
    "[0.1.0-alpha.1]: https://example.invalid/v0.1.0-alpha.1",
  ].join("\n");
  expect(changelogSection(text, "0.1.0-alpha.2")).toEqual({ date: "2026-12-26", body: "### Fixed\n- b" });
  expect(changelogSection(text, "0.1.0-alpha.1")).toEqual({ date: "2026-12-25", body: "### Added\n- a" });
  expect(changelogSection(text, "0.1.0-alpha.3")).toBeNull();
});

test("hotfix needs both the tag prefix and the hotfix branch", () => {
  expect(isHotfix("hotfix: 0.1.1", "Merge pull request #9 from me/hotfix/xss")).toBe(true);
  expect(isHotfix("hotfix: 0.1.1", "fix: xss (#9)")).toBe(false);
  expect(isHotfix("chore(release): 0.1.1", "Merge branch 'hotfix/xss'")).toBe(false);
});
