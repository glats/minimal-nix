# Agent instructions

This is a minimal two-host Nix flake: `minimal-linux` is x86_64 NixOS with kmscon, and `minimal-mac` is aarch64-darwin with Determinate Nix. `nixuser` is the user on both hosts.

## Commands

Run from the repository root after every Nix change:

```sh
nix fmt .#
nix flake check --no-build
nix eval .#nixosConfigurations.minimal-linux.config.system.build.toplevel.drvPath
nix eval .#darwinConfigurations.minimal-mac.config.system.build.toplevel.drvPath
```

## Layout

- `flake.nix` — inputs and the two configuration outputs.
- `hosts/minimal-linux/configuration.nix` — Linux system configuration.
- `hosts/minimal-mac/configuration.nix` — macOS system configuration.
- `home/shared.nix` — packages shared by both users; Codex belongs here.
- `PARTITIONING.md` and `POST_INSTALL.md` — agent runbooks for irreversible installation and activation work.
- `NEXT_STEPS.md` — approved follow-up directions; it is planning, not automatic implementation scope.

The canonical checkouts are `/Users/nixuser/.nix` on macOS and `/home/nixuser/.nixos` on Linux; `/etc/nixos` symlinks to the Linux checkout.

## Non-negotiable rules

- Keep the flake flat. Do not add flake-parts, disko, secret managers, or abstractions without explicit approval.
- Never create or edit `hosts/minimal-linux/hardware-configuration.nix` in this repository. It is generated on the installation target and may be committed locally by its owner.
- Keep kmscon at its default `xterm-256color` capability. Do not set `COLORTERM` or claim truecolor support.
- Keep `pkgs.codex` as the only shared Codex installation. Never automate `codex login` or store credentials, API keys, password hashes, or Codex state in the repository.
- Keep Determinate Nix enabled on macOS with `nix.enable = false` and `determinateNix.enable = true`.

## Approval boundaries

- Ask before partitioning, formatting, `nixos-install`, `darwin-rebuild switch`, or any command that alters a running or target system.
- Do not add a Git remote, publish, or commit unless the human explicitly requests it.
- Update the relevant runbook when changing installation, activation, or authentication behavior.
