{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.nixosModules.tailscale-gui = {pkgs, ...}: {
    imports = [self.nixosModules.tailscale];

    # GUIs talk to tailscaled as the user; without operator rights every action is denied.
    services.tailscale.extraSetFlags = ["--operator=${username}"];

    environment.systemPackages = [pkgs.ktailctl];
  };
}
