{ ... }:
{
  nix.enable = false;
  determinateNix.enable = true;

  users.users.nixuser = {
    home = "/Users/nixuser";
    shell = "/bin/zsh";
  };

  home-manager = {
    useUserPackages = true;
    users.nixuser = {
      imports = [ ../../home/shared.nix ];
      home.username = "nixuser";
      home.homeDirectory = "/Users/nixuser";
      home.stateVersion = "25.05";
    };
  };

  system.stateVersion = 5;
}
