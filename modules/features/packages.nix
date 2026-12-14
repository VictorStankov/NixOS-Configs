{
  self,
  inputs,
  config,
  ...
}: let
  inherit (config) username;
in {
  # Packages that should be installed to the user profile.
  flake.homeModules.packages = {pkgs, ...}: {
    home.packages = with pkgs; [
      brave
      obsidian
      telegram-desktop
      spotify
      rustdesk-flutter
      qalculate-qt
      libreoffice
      lazygit
      tmux
      localsend
      ncdu
      inputs.notion-calendar.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };

  flake.nixosModules.packages = {
    pkgs,
    pkgs-stable,
    ...
  }: {
    # List packages installed in system profile. To search, run:
    # $ nix search wget
    environment.systemPackages = with pkgs; [
      direnv
      nix-direnv

      btop
      yazi
      ghostty
      python315
      uv
      gnumake

      alejandra

      # Needed for hyprland?
      kitty

      claude-code

      pkgs-stable.anydesk

      # Installed system-wide so its polkit action gets registered
      (callPackage ../../pkgs/voltius.nix {})
    ];

    # `nh os switch` with no arguments rebuilds from this repo.
    programs.nh = {
      enable = true;
      flake = "/home/${username}/nixos_configs";
    };

    home-manager.users.${username}.imports = [self.homeModules.packages];
  };
}
