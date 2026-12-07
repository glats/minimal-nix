# Agent runbook: post-installation

This runbook tells an agent how to help a human activate a host safely. The default hostnames are `minimal-linux` and `minimal-mac`; replace both the flake output key and the host configuration value together.

## Agent rules

- Run the verification command after any configuration change.
- Ask the human before an activation that changes a running system.
- Never run an interactive login, password command, or command that consumes an API key. Print it for the human instead.
- Never write credentials, Codex state, or passwords into this repository.

## macOS bootstrap

1. Tell the human to install Determinate Nix from <https://determinate.systems/nix>. The Darwin configuration disables nix-darwin's Nix management and enables the Determinate module.
2. Confirm that the `nixuser` macOS account already exists. nix-darwin configures it but does not create an interactive macOS account.
3. Keep this checkout at `/Users/nixuser/.nix`, then ask for approval before the activation command.

Give the human this command after approval:

```sh
darwin-rebuild switch --flake /Users/nixuser/.nix#minimal-mac
```

Verify without activating when requested:

```sh
nix eval /Users/nixuser/.nix#darwinConfigurations.minimal-mac.config.system.build.toplevel.drvPath
```

## Codex authentication

Codex is installed only through the shared Home Manager package list. Tell the human to authenticate interactively after activation; do not execute these commands as an agent.

For an SSH or headless Linux console, start device authorization yourself:

```sh
codex login --device-auth
```

For macOS browser OAuth, run the interactive command yourself:

```sh
codex login
```

To use an API key already supplied by your user environment, pass it through standard input yourself:

```sh
printenv OPENAI_API_KEY | codex login --with-api-key
```

No credential, API key, Codex configuration, or automated login is committed to this repository.
