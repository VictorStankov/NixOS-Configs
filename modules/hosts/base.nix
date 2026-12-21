{config, ...}: let
  inherit (config) username;
in {
  # Bare minimum shared by every host, including headless servers.
  flake.nixosModules.base = {...}: {
    # Set your time zone.
    time.timeZone = "Europe/Sofia";

    # Select internationalisation properties.
    i18n.defaultLocale = "en_US.UTF-8";

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users.${username} = {
      isNormalUser = true;
      description = "Victor Stankov";
      extraGroups = ["wheel"];
    };

    # Allow unfree packages
    nixpkgs.config.allowUnfree = true;

    nix.settings.experimental-features = ["nix-command" "flakes"];
  };
}
