{config, ...}: let
  inherit (config) username;
in {
  flake.nixosModules.virtualbox = {
    virtualisation.virtualbox.host.enable = true;
    users.users.${username}.extraGroups = ["vboxusers"];
  };
}
