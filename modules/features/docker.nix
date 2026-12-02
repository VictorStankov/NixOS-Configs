{
  flake.nixosModules.docker = {pkgs, ...}: {
    # Rootless so Docker's bridges live in their own network namespace; on the host
    # they show up as new LANs and make the AWS VPN client drop its sessions.
    virtualisation.docker.enable = false;
    virtualisation.docker.rootless = {
      enable = true;
      setSocketVariable = true;
    };

    environment.systemPackages = with pkgs; [
      docker
      docker-compose
    ];
  };
}
