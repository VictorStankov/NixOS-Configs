{
  self,
  inputs,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.nixosModules.common = {...}: {
    imports = [
      self.nixosModules.base
      inputs.home-manager.nixosModules.home-manager
      self.nixosModules.pkgs-stable
    ];

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "bg_BG.UTF-8";
      LC_IDENTIFICATION = "bg_BG.UTF-8";
      LC_MEASUREMENT = "bg_BG.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "bg_BG.UTF-8";
      LC_NUMERIC = "bg_BG.UTF-8";
      LC_PAPER = "bg_BG.UTF-8";
      LC_TELEPHONE = "bg_BG.UTF-8";
      LC_TIME = "en_GB.UTF-8";
    };

    # Configure keymap in X11
    services.xserver.xkb = {
      layout = "us";
      variant = "";
    };

    users.users.${username}.extraGroups = ["networkmanager"];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.${username} = {
        home.username = username;
        home.homeDirectory = "/home/${username}";
      };
    };
  };
}
