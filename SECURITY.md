<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Security Policy

## Supported versions

Only the latest commit on `main` receives security fixes.

## Reporting a vulnerability

Please report vulnerabilities privately through [GitHub security advisories](https://github.com/farhnkrnapratma/nixos/security/advisories/new) or by email to [contact@fkp.my.id](mailto:contact@fkp.my.id). Do not open a public issue, discussion or pull request for a suspected vulnerability before it is fixed.

Please include a description of the problem and its impact, steps to reproduce (a proof of concept if you have one), and the version or commit you tested.

## Scope

In scope are flaws in the published configuration and scripts, in particular `scripts/envcrypt`, the handling of `secrets/`, and settings that expose a service or weaken the hosts. Third-party dependencies and services are out of scope; report those to their maintainers.

## What to expect

This configuration is maintained by one person, so responses are best-effort: an acknowledgment within a week, and a fix prioritised by severity. Please allow time for a fix before any public disclosure. Valid reports are credited, with your permission, in the release notes.
