{
  flake.nixosModules.caddy = {pkgs, ...}: {
    services.caddy = {
      enable = true;
      package = pkgs.caddy.withPlugins {
        plugins = ["github.com/caddy-dns/cloudflare@v0.2.4"];
        hash = "sha256-tubXIDCJnO2mvdnPlZclwDhNGaeeYLSt7lnni3+pXDo=";
      };
      configFile = ../../configs/caddy/Caddyfile;
      # Not in the store; create it on the VM, see the Caddyfile for what the token is used for.
      #   sudo install -Dm600 /dev/stdin /var/lib/secrets/caddy.env <<< 'CLOUDFLARE_API_TOKEN=...'
      environmentFile = "/var/lib/secrets/caddy.env";
    };
    networking.firewall.allowedTCPPorts = [80 443];
    networking.firewall.allowedUDPPorts = [443]; # 443/udp for HTTP/3.
  };
}
