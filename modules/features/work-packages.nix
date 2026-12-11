{
  self,
  inputs,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.work-packages = {pkgs, ...}: {
    home.packages = with pkgs; [
      slack
      teams-for-linux
      jetbrains.pycharm
      jetbrains.datagrip
      opentofu
      awscli2
      bruno
    ];
  };

  flake.nixosModules.work-packages = {pkgs-stable, ...}: {
    imports = [inputs.awsvpnclient.nixosModules.default];
    programs.awsvpnclient.enable = true;

    environment.systemPackages = [
      pkgs-stable.azure-cli
    ];

    # NetBird client daemon plus the tray UI; join with `netbird up`.
    services.netbird.enable = true;
    services.netbird.ui.enable = true;

    home-manager.users.${username}.imports = [self.homeModules.work-packages];
  };
}
