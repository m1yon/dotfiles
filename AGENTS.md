# Repository Agent Rules

## Rules and what enforces them

This table pairs each rule with what enforces it. Run `/pstack:correct` when the same correction comes up again, so it fixes the class and updates this table.

| Rule | Enforced by |
| --- | --- |
| Verify every change with `task check`. Any evaluation warning fails it. | `task check` builds `checks.<system>.all` with `--option abort-on-warn true`. That evaluates both hosts and both Home Manager outputs and runs every flake check. CI runs `task check` on every PR. |
| Install packages and set macOS defaults through Nix, never by hand. | The `agent-guard` PreToolUse hook in the `machines` plugin of m1yon/michael-ai blocks brew changes, global npm, pnpm, yarn and bun installs, `nix profile`, `nix-env` and `defaults write`. The tests in michael-ai cover it. GUIs, app installers and vendor CLIs are covered by these docs only. |
| Stop a process by its PID, never by a name pattern. | The `agent-guard` hook blocks `pkill` and `killall`, because a pattern also matches processes the agent did not start. The tests in michael-ai cover it. |
| Nix owns T3 Code's background service, `t3code.service`. | The `agent-guard` hook blocks `t3 up`, `t3 service install` and `t3 service uninstall`, which replace or remove that unit. The tests in michael-ai cover it. |
| Files that tools write at runtime stay out of the repo. | The global git ignores (`home/shared/programs/git.nix`) cover `.DS_Store` and `.claude/settings.local.json`. |
| Tools with their own updater are bootstrapped by Nix and never pinned. | These docs only. |

## Declarative system management

- Manage system packages, apps, casks, services, settings, defaults, and behavior through the Nix flake or modules.
- Homebrew is allowed only as the nix-darwin/nix-homebrew backend declared in `darwin/homebrew.nix`.
- Unless explicitly asked, do not change system or app settings through GUIs, vendor CLIs, or files outside the Nix-managed configuration.
- Project-local dependency commands, such as `bun install` inside `scripts/bun/`, may update a project's dependencies and lockfiles.
- T3 Code, Claude Code and Codex update themselves. Nix only installs them the first time, in `home/linux/programs/t3code.nix` and `home/shared/programs/agent-clis.nix`. Do not package them in Nix or pin their versions.

## Agent configuration

[m1yon/michael-ai](https://github.com/m1yon/michael-ai) owns the agent Setup. That covers the agent links, settings, hooks, skills, and instructions. Do not add any of them here. `system/michael-ai.nix` only clones the repo and runs `michael-ai init`, so change the Setup in michael-ai.

## Verification

- Agents may stage newly added, imported Nix files when flake evaluation requires it; do not stage unrelated changes.

## Rebuild permissions

- After `task check` passes, run `task rebuild` on nixbook from the checkout that holds the change. Do not ask Michael first.
- An agent on nixbook has no terminal for the sudo prompt:
  1. Call T3 Code's `request_secret` with `delivery: "file"`.
  2. Run `SUDO_PASSWORD_FILE=<file> task rebuild`.
  3. Delete the file.
- If `task rebuild` needs a terminal, such as on the Mac, ask Michael to run it.
