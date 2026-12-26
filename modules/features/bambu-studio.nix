{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.bambu-studio = {pkgs, ...}: {
    # Unfree, so not on cache.nixos.org; builds from source.
    home.packages = [pkgs.bambu-studio];
  };

  flake.nixosModules.bambu-studio = {
    home-manager.users.${username}.imports = [self.homeModules.bambu-studio];
  };
}
