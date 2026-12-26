{
  # Settings in the JSON file are re-applied on every start; anything else changed in the web UI is kept.
  flake.nixosModules.adguardhome = {lib, ...}: {
    services.adguardhome = {
      enable = true;
      mutableSettings = true;
      openFirewall = true; # Web UI on :3000.
      settings = lib.importJSON ../../configs/adguardhome/settings.json;
    };
    networking.firewall.allowedTCPPorts = [53];
    networking.firewall.allowedUDPPorts = [53];
  };
}
