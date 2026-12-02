{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.discord = {pkgs, ...}: {
    home.packages = [
      pkgs.discord
      (pkgs.callPackage ../../pkgs/vesktop.nix {})
    ];
  };

  flake.nixosModules.discord = {
    home-manager.users.${username}.imports = [self.homeModules.discord];
  };
}
