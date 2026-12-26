{
  # Static site served straight from the store by Caddy, see the Caddyfile.
  flake.nixosModules.it-tools = {pkgs, ...}: {
    systemd.services.caddy.environment.IT_TOOLS_ROOT = "${pkgs.it-tools}/lib";
  };
}
