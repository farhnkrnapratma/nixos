// SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
//
// SPDX-License-Identifier: MIT OR Apache-2.0

import { expect, test } from "bun:test";
import {
  changelogSection,
  compare,
  format,
  isCalendarDate,
  isHotfix,
  isNextStep,
  jakartaDate,
  parseVersion,
} from "./release-gate.ts";

const v = (s: string) => parseVersion(s)!;

test("parses SemVer versions with dated pre-releases", () => {
  expect(v("v0.1.0-alpha.20270102.1")).toEqual({ major: 0, minor: 1, patch: 0, pre: { label: "alpha", date: "20270102", n: 1 } });
  expect(v("v0.3.2")).toEqual({ major: 0, minor: 3, patch: 2 });
  expect(v("v1.0.0")).toEqual({ major: 1, minor: 0, patch: 0 });
  expect(v("v12.4.0-beta.20270102.3")).toEqual({ major: 12, minor: 4, patch: 0, pre: { label: "beta", date: "20270102", n: 3 } });
  expect(v("v0.1.0-rc.20280229.12")).toEqual({ major: 0, minor: 1, patch: 0, pre: { label: "rc", date: "20280229", n: 12 } });
  for (const bad of [
    "v01.0.0",
    "v1.0",
    "v0.1.0-alpha.1", // the undated form of v2
    "v0.1.0-alpha1",
    "v0.1.0-alpha.20270102.0",
    "v0.1.0-alpha.20270102.01",
    "v0.1.0-alpha.20270102",
    "v0.1.0-alpha.020270102.1", // zero-padded date
    "v0.1.0-alpha.2027012.1",
    "v0.1.0-alpha.20270231.1", // no 31 February
    "v0.1.0-alpha.20271301.1",
    "v0.1.0-alpha.20270100.1",
    "v0.1.0-alpha.20270229.1", // 2027 is not a leap year
    "v0.1.0-alpha.2027-01-02.1",
    "v2026.12.22.4",
    "v0.01.0",
    "v0.1.0-dev.20270102.1",
  ])
    expect(parseVersion(bad)).toBeNull();
});

test("validates calendar dates", () => {
  expect(isCalendarDate("20280229")).toBe(true);
  expect(isCalendarDate("20270229")).toBe(false);
  expect(isCalendarDate("20271231")).toBe(true);
  expect(isCalendarDate("20270431")).toBe(false);
});

test("formats back to the tag without the v", () => {
  for (const t of ["0.1.0-alpha.20270102.3", "0.10.4", "0.2.0-beta.20270110.1", "2.1.0-rc.20270301.2"]) expect(format(v(t))).toBe(t);
});

test("orders by major.minor.patch, then alpha < beta < rc < final, then day, then N", () => {
  const sorted = [
    "0.1.0",
    "0.1.0-alpha.20270103.1",
    "0.1.0-alpha.20270102.10",
    "0.1.0-rc.20270101.1",
    "0.1.0-alpha.20270102.2",
    "0.1.0-beta.20270104.1",
    "0.1.1-alpha.20270101.1",
    "1.0.0-alpha.20261201.1",
    "0.10.0",
  ]
    .map(v)
    .sort(compare);
  expect(sorted).toEqual(
    [
      "0.1.0-alpha.20270102.2",
      "0.1.0-alpha.20270102.10",
      "0.1.0-alpha.20270103.1",
      "0.1.0-beta.20270104.1",
      "0.1.0-rc.20270101.1",
      "0.1.0",
      "0.1.1-alpha.20270101.1",
      "0.10.0",
      "1.0.0-alpha.20261201.1",
    ].map(v),
  );
});

test("allows exactly one step", () => {
  const ok = [
    ["0.1.0-alpha.20270102.1", "0.1.0-alpha.20270102.2"], // same day: N+1
    ["0.1.0-alpha.20270102.4", "0.1.0-alpha.20270103.1"], // later day: N=1
    ["0.1.0-alpha.20270102.4", "0.1.0-alpha.20270120.1"],
    ["0.1.0-alpha.20270102.9", "0.1.0-beta.20270102.1"], // next label, same day
    ["0.1.0-alpha.20270102.9", "0.1.0-beta.20270105.1"],
    ["0.1.0-beta.20270105.3", "0.1.0-rc.20270106.1"],
    ["0.1.0-rc.20270106.2", "0.1.0"],
    ["0.1.0", "0.1.1"],
    ["0.1.0", "0.2.0-alpha.20270201.1"],
    ["0.1.0", "0.1.1-rc.20270201.1"],
    ["0.1.3", "0.2.0"],
    ["0.9.4", "0.10.0"],
    ["0.9.4", "1.0.0"],
    ["1.4.2", "2.0.0-alpha.20270301.1"],
    ["1.0.0-rc.20270301.1", "1.0.0"],
  ];
  const bad = [
    ["0.1.0-alpha.20270102.1", "0.1.0-alpha.20270102.3"], // same day skips N
    ["0.1.0-alpha.20270102.1", "0.1.0-alpha.20270102.1"],
    ["0.1.0-alpha.20270102.4", "0.1.0-alpha.20270103.2"], // later day must restart at 1
    ["0.1.0-alpha.20270103.1", "0.1.0-alpha.20270102.2"], // earlier day
    ["0.1.0-alpha.20270105.1", "0.1.0-beta.20270104.1"], // next label on an earlier day
    ["0.1.0-alpha.20270102.2", "0.1.0-beta.20270103.2"], // next label must start at 1
    ["0.1.0-alpha.20270102.4", "0.1.0-rc.20270103.1"], // skips beta
    ["0.1.0-beta.20270102.1", "0.1.0"], // skips rc
    ["0.1.0-alpha.20270102.2", "0.1.1-alpha.20270103.1"],
    ["0.1.0", "0.1.2"],
    ["0.1.0", "0.2.1"],
    ["0.1.0", "0.2.0-beta.20270201.2"],
    ["0.9.4", "1.0.1"],
    ["1.2.0", "2.1.0"],
    ["1.2.0", "3.0.0"],
    ["0.1.0-rc.20270301.1", "1.0.0"],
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
    "## [0.1.0-alpha.20261226.1] - 2026-12-26",
    "### Fixed",
    "- b",
    "## [0.1.0-alpha.20261225.1] - 2026-12-25",
    "### Added",
    "- a",
    "",
    "[0.1.0-alpha.20261225.1]: https://example.invalid/v0.1.0-alpha.20261225.1",
  ].join("\n");
  expect(changelogSection(text, "0.1.0-alpha.20261226.1")).toEqual({ date: "2026-12-26", body: "### Fixed\n- b" });
  expect(changelogSection(text, "0.1.0-alpha.20261225.1")).toEqual({ date: "2026-12-25", body: "### Added\n- a" });
  expect(changelogSection(text, "0.1.0-alpha.20261227.1")).toBeNull();
});

test("hotfix needs both the tag prefix and the hotfix branch", () => {
  expect(isHotfix("hotfix: 0.1.1", "Merge pull request #9 from me/hotfix/xss")).toBe(true);
  expect(isHotfix("hotfix: 0.1.1", "fix: xss (#9)")).toBe(false);
  expect(isHotfix("chore(release): 0.1.1", "Merge branch 'hotfix/xss'")).toBe(false);
});
