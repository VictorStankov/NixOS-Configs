{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.stremio = {pkgs, ...}: {
    # The old `stremio` package was dropped from nixpkgs (qt5 webengine)
    home.packages = [pkgs.stremio-linux-shell];
  };

  flake.nixosModules.stremio = {
    home-manager.users.${username}.imports = [self.homeModules.stremio];
  };
}
