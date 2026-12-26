{
  # Behind Caddy, so any Host header is fine.
  flake.nixosModules.homepage = {lib, ...}: {
    services.homepage-dashboard = {
      enable = true;
      allowedHosts = "*";
    };
    # Serve the repo's YAML instead of the files the module generates from Nix options.
    environment.etc = lib.genAttrs (map (name: "homepage-dashboard/${name}.yaml") ["bookmarks" "services" "settings" "widgets"]) (
      path: {source = lib.mkForce (../../configs/homepage + "/${baseNameOf path}");}
    );
    # The module only grants full /proc (needed by the CPU widget) based on its own `widgets` option.
    systemd.services.homepage-dashboard.serviceConfig.ProcSubset = lib.mkForce "all";
  };
}
