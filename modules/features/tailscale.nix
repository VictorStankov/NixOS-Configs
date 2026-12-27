{
  flake.nixosModules.tailscale = {
    # Run `sudo tailscale up` once per host to log in; the node key persists in /var/lib/tailscale.
    services.tailscale = {
      enable = true;
      openFirewall = true;
    };
  };
}
