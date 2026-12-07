{ lib, ... }:
{
  imports = lib.optional (builtins.pathExists ./hardware-configuration.nix) ./hardware-configuration.nix;

  # The generated hardware module overrides this default after installation.
  fileSystems."/" = lib.mkDefault {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "minimal-linux";
  networking.useNetworkd = true;
  systemd.network = {
    enable = true;
    networks."40-all" = {
      matchConfig.Name = "*";
      DHCP = "yes";
    };
  };

  services.openssh.enable = true;
  services.kmscon = {
    enable = true;
    hwRender = false;
    useXkbConfig = true;
  };

  users.users.nixuser = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };

  home-manager = {
    useUserPackages = true;
    users.nixuser = {
      imports = [ ../../home/shared.nix ];
      home.username = "nixuser";
      home.homeDirectory = "/home/nixuser";
      home.stateVersion = "25.05";
    };
  };

  system.stateVersion = "26.05";
}
