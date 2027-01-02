<!--
SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama

SPDX-License-Identifier: MIT OR Apache-2.0
-->

# Add a program

Add an application or CLI tool to every host, or to one host. Use this when a package should be installed and configured by the flake instead of by hand.

## Prerequisites

- The flake cloned and a host applied ([Apply a host](../01-getting-started/01-apply-a-host.md)).
- A feature branch: `git switch -c feature/add-<name> develop`.

## Steps

1. **Create the module.** Each program is one file in `modules/programs/`. A Home Manager program (per-user settings) sets `flake.modules.homeManager.<name>`; a system service sets `flake.modules.nixos.<name>`. Every `.nix` file under `modules/` is loaded automatically, so you do not register the file anywhere. For example, `modules/programs/jq.nix`:

   ```nix
   # SPDX-FileCopyrightText: 2026 Farhan Kurnia Pratama
   #
   # SPDX-License-Identifier: MIT OR Apache-2.0

   {
     flake.modules.homeManager.jq = {
       programs.jq.enable = true;
     };
   }
   ```

2. **Import it where it belongs.** A loaded module does nothing until a profile or host imports it by name. For every host, add it to `flake.modules.homeManager.base` in `modules/profiles/base.nix`:

   ```nix
   imports = with hm; [
     aria2
     bat
     jq
     # …
   ];
   ```

   For desktop hosts only, use `homeManager.graphical` in `modules/profiles/graphical.nix`. For one host only, import it in `modules/hosts/<host>/default.nix`.

3. **Format and check.** `run fmt` formats the new file; `run check` evaluates every host, so a typo fails here instead of during a switch:

   ```sh
   run fmt
   run check
   ```

   A successful check ends with `✅ checks.x86_64-linux.treefmt`.

4. **Apply it** on the machine you are on:

   ```sh
   run rebuild
   ```

5. **Commit** with a signed-off Conventional Commit:

   ```sh
   git add modules/programs/jq.nix modules/profiles/base.nix
   git commit -s -m "feat(programs): add jq"
   ```

## Troubleshooting

- **`error: attribute 'jq' missing`** during the check: the name in `imports` does not match the attribute in the module file (`flake.modules.homeManager.jq`). They must be identical.
- **`run check` fails with a formatting diff:** run `run fmt`, then check again.
- **The REUSE check fails in CI:** the new file lacks the SPDX header shown in step 1.

## See also

- [The dendritic layout](../04-explanation/01-dendritic-layout.md): why modules are loaded automatically but imported by name.
- [Modules](../03-reference/05-modules.md): every existing module and folder.

---

← [Apply a host](../01-getting-started/01-apply-a-host.md) · [Index](../README.md) · [Add a host](02-add-a-host.md) →
