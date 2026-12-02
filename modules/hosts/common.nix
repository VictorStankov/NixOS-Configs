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
      inputs.home-manager.nixosModules.home-manager
      self.nixosModules.pkgs-stable
    ];

    # Set your time zone.
    time.timeZone = "Europe/Sofia";

    # Select internationalisation properties.
    i18n.defaultLocale = "en_US.UTF-8";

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

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users.${username} = {
      isNormalUser = true;
      description = "Victor Stankov";
      extraGroups = ["networkmanager" "wheel"];
    };

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.${username} = {
        home.username = username;
        home.homeDirectory = "/home/${username}";
      };
    };

    # Allow unfree packages
    nixpkgs.config.allowUnfree = true;

    nix.settings.experimental-features = ["nix-command" "flakes"];
  };
}
