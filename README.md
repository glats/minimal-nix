# Minimal macOS M1 and Linux AMD64 Nix flake

This repository configures `minimal-mac` (Apple Silicon macOS with Determinate Nix) and `minimal-linux` (x86_64 NixOS with kmscon). Both hosts use the `nixuser` account and install Codex through Home Manager.

## TL;DR

Keep the macOS checkout at `/Users/nixuser/.nix` and the Linux checkout at `/home/nixuser/.nixos`. Linux additionally exposes that checkout as `/etc/nixos` through a symlink, so standard NixOS tooling and the user edit the same flake.

### macOS M1

Install Determinate Nix first, ensure the macOS account `nixuser` already exists, and clone or copy this repository locally. The first activation bootstraps nix-darwin; it changes the running Mac, so run it only after human approval.

```sh
REPO="$HOME/.nix"
cd "$REPO"
nix flake check --no-build
nix build .#darwinConfigurations.minimal-mac.config.system.build.toplevel
sudo nix run --extra-experimental-features 'nix-command flakes' nix-darwin/nix-darwin-26.05#darwin-rebuild -- switch --flake "$REPO#minimal-mac"
```

For later activations:

```sh
REPO="$HOME/.nix"
sudo darwin-rebuild switch --flake "$REPO#minimal-mac"
codex login
```

### Linux AMD64

Boot a NixOS ISO in UEFI mode and follow [`PARTITIONING.md`](PARTITIONING.md) before these commands. Partitioning, formatting, installation, and password setup require explicit human approval.

```sh
REPO=/mnt/home/nixuser/.nixos
nix flake check --no-build "$REPO"
nix build "$REPO#nixosConfigurations.minimal-linux.config.system.build.toplevel"
sudo nixos-install --flake "$REPO#minimal-linux"
sudo nixos-enter --root /mnt -c 'passwd nixuser'
```

After booting the installed system:

```sh
REPO=/home/nixuser/.nixos
sudo nixos-rebuild switch --flake "$REPO#minimal-linux"
codex login --device-auth
```

## Agent workflow

Read [`AGENTS.md`](AGENTS.md) before changing the flake. It contains the exact checks, architecture boundaries, and operations that require human approval. [`POST_INSTALL.md`](POST_INSTALL.md) is the macOS and Codex runbook; [`PARTITIONING.md`](PARTITIONING.md) is the Linux installer runbook.

[`NEXT_STEPS.md`](NEXT_STEPS.md) contains agent-oriented follow-up plans for adopting macm5, adding Homebrew, and generating safe shared Codex defaults.
