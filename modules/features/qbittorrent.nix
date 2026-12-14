{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.qbittorrent = {pkgs, ...}: {
    home.packages = [pkgs.qbittorrent];
  };

  flake.nixosModules.qbittorrent = {
    home-manager.users.${username}.imports = [self.homeModules.qbittorrent];
  };
}
