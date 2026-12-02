{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.gaming = {pkgs, ...}: {
    home.packages = with pkgs; [
      lutris
      prismlauncher
    ];
  };

  flake.nixosModules.gaming = {
    # Steam needs 32-bit graphics drivers, which this also enables.
    programs.steam.enable = true;

    # Don't throttle processes that take split-lock traps; Ubisoft games
    # (e.g. AC Black Flag Resynced) hit them constantly and appear to hang.
    boot.kernel.sysctl."kernel.split_lock_mitigate" = 0;

    home-manager.users.${username}.imports = [self.homeModules.gaming];
  };
}
