# Agent runbook: manual UEFI/GPT installation for minimal-linux

This runbook tells an agent how to guide a human through a Linux installation. Partitioning and formatting erase data: an agent must identify the disk and present the plan, then wait for explicit human approval before any destructive command.

Replace `<disk>`, `<esp>`, `<root>`, and `<repository-path>` with the correct local values. An NVMe example is `/dev/nvme0n1`, `/dev/nvme0n1p1`, and `/dev/nvme0n1p2`.

The installed checkout lives at `/home/nixuser/.nixos`. `/etc/nixos` is a symlink to that path so both the standard NixOS location and the user-visible repository remain valid.

`minimal-linux` is the default hostname. Change the `nixosConfigurations.minimal-linux` key and the hostname setting in `flake.nix` and `hosts/minimal-linux/configuration.nix` if you want another name.

## Partition the disk

1. Confirm the live environment booted in UEFI mode and inspect disks with `lsblk -f`.
2. Present the selected disk, partition plan, and data-loss warning to the human.
3. Only after approval, boot the NixOS installer in UEFI mode and create a GPT table with `gdisk <disk>`:

1. Create partition 1: 512 MiB EFI System Partition, type code `EF00`.
2. Create partition 2: use the remaining space for the Linux root partition, type code `8300`.
3. Write the partition table and confirm the device names assigned by the kernel.

## Format and mount

Only after approval, format root, mount it at `/mnt`, then format and mount the ESP at `/mnt/boot`:

```sh
mkfs.ext4 -L nixos <root>
mount <root> /mnt
mkfs.fat -F 32 -n EFI <esp>
mkdir -p /mnt/boot
mount <esp> /mnt/boot
```

## Generate hardware settings and install

After both filesystems are mounted, copy the repository to the installed system, then generate the host-specific hardware file there. It is intentionally not stored in this repository before installation. Ask for approval before `nixos-install` because it writes the target system.

```sh
REPO=/mnt/home/nixuser/.nixos
mkdir -p /mnt/home/nixuser
cp -R <repository-path> "$REPO"
ln -s /home/nixuser/.nixos /mnt/etc/nixos
nixos-generate-config --show-hardware-config > "$REPO/hosts/minimal-linux/hardware-configuration.nix"
git -C "$REPO" add hosts/minimal-linux/hardware-configuration.nix
nixos-install --flake "$REPO#minimal-linux"
nixos-enter --root /mnt -c 'passwd nixuser'
nixos-enter --root /mnt -c 'chown -R nixuser /home/nixuser/.nixos'
```

The flake deliberately contains no password or password hash. The final command sets the local `nixuser` password before the first boot. Commit the generated hardware file locally if you want future rebuilds to remain hardware-specific; do not publish it unless its device paths are appropriate for the destination machine.

Verify the generated configuration before installation:

```sh
nix flake check --no-build /mnt/home/nixuser/.nixos
nix eval /mnt/home/nixuser/.nixos#nixosConfigurations.minimal-linux.config.system.build.toplevel.drvPath
```
