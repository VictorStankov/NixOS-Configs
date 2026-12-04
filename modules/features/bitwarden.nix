{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.bitwarden = {pkgs, ...}: let
    # Patched so file dialogs work, see pkgs/bitwarden-desktop.nix
    bitwarden = pkgs.callPackage ../../pkgs/bitwarden-desktop.nix {};
  in {
    home.packages = [bitwarden];

    # Bitwarden writes this itself with the unwrapped store path, which would
    # skip the fix above
    xdg.configFile."autostart/bitwarden.desktop" = {
      force = true;
      text = ''
        [Desktop Entry]
        Type=Application
        Name=Bitwarden
        Exec=${bitwarden}/bin/bitwarden --autostart
        Icon=bitwarden
      '';
    };
  };

  flake.nixosModules.bitwarden = {
    home-manager.users.${username}.imports = [self.homeModules.bitwarden];
  };
}
