# Agent roadmap

This file lists approved directions for the next change. It is not an instruction to implement them all. An agent must take one work item at a time, verify its current API/options, and ask for approval before changing a host configuration or activating a system.

## 1. Adopt the configuration on macm5

**Goal:** make the Darwin output describe the real M1 host `macm5` rather than the starter name `minimal-mac`.

1. Confirm the macOS account name and the intended checkout path on macm5.
2. Rename the `darwinConfigurations.minimal-mac` output and host references together.
3. Evaluate the renamed target before activation.
4. Ask for approval, then run the documented `darwin-rebuild switch` command.

**Acceptance:** `nix eval .#darwinConfigurations.macm5.config.system.build.toplevel.drvPath` succeeds and the activation uses `#macm5`.

## 2. Add Homebrew ownership for macm5

**Goal:** let nix-darwin declare macOS-only formulae and casks that are unavailable or unsuitable in nixpkgs.

Homebrew is not installed by `homebrew.enable`; the human must install Homebrew first. On Apple Silicon, verify the actual prefix with `brew --prefix` before configuring it. Do not assume a prefix or add Homebrew packages that exist satisfactorily in nixpkgs.

Suggested minimal module shape, after verifying the exact nix-darwin options for the pinned release:

```nix
homebrew = {
  enable = true;
  brews = [ ];
  casks = [ ];
};
```

The nix-darwin module generates a Brewfile and invokes Homebrew Bundle during activation. Its default activation behavior is idempotent: it does not automatically update or upgrade every Homebrew package. Do not enable automatic upgrades or cleanup without explicit approval.

**Acceptance:** the required Homebrew app list is explicit, `nix flake check --no-build` passes, and the human approves the first activation that invokes Homebrew.

## 3. Generate one shared Codex configuration

**Goal:** manage safe, non-secret Codex defaults declaratively for both macOS and Linux.

Codex reads user configuration from `~/.codex/config.toml` on both platforms. Add the generated file to `home/shared.nix`, not to a host module, so it has one source of truth:

```nix
home.file.".codex/config.toml".text = ''
  approval_policy = "on-request"
  sandbox_mode = "workspace-write"
'';
```

Before adding real values, confirm each key against the current Codex configuration reference and ask the human to choose its approval and sandbox policy. Never generate `auth.json`, provider credentials, API keys, a `CODEX_HOME` override, or machine-specific notification commands. Interactive `codex login` must keep managing authentication separately from the Nix-generated config file.

**Acceptance:** both Home Manager evaluations expose the same generated `~/.codex/config.toml`, `pkgs.codex` remains installed exactly once, and no generated file contains a credential or `CODEX_HOME` setting.

## 4. Add only proven shared tools

When a tool is needed on both hosts, first verify it exists and supports `x86_64-linux` and `aarch64-darwin`. Put it in `home/shared.nix`. Put macOS-only graphical applications in the Darwin/Homebrew configuration and Linux-only services in the NixOS host configuration.

**Acceptance:** run the checks in `AGENTS.md` after every Nix change. Do not add a tool simply because it might be useful later.
