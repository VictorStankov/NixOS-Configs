{
  self,
  inputs,
  config,
  ...
}: let
  inherit (config) username;
in {
  # Headless Proxmox VM for projects and home-network services.
  flake.nixosModules.sentinel-projects = {
    modulesPath,
    ...
  }: {
    imports = [
      ./_hardware-configuration.nix
      # Drops docs, command-not-found, fontconfig and other desktop leftovers.
      (modulesPath + "/profiles/minimal.nix")

      self.nixosModules.base
      self.nixosModules.home-manager
      self.nixosModules.it-tools
      self.nixosModules.firefly-iii
      self.nixosModules.zsh
      self.nixosModules.neovim
      self.nixosModules.adguardhome
      self.nixosModules.homepage
      self.nixosModules.caddy
      self.nixosModules.tailscale
    ];

    # Bootloader. Expects the VM to use OVMF (UEFI) firmware.
    boot.loader.systemd-boot.enable = true;
    boot.loader.systemd-boot.configurationLimit = 10;
    boot.loader.efi.canTouchEfiVariables = true;

    networking.hostName = "sentinel-projects"; # Define your hostname.

    # Lets Proxmox see the IP and shut the VM down cleanly. Enable "QEMU Guest Agent" in the VM options.
    services.qemuGuest.enable = true;

    # Exit node and LAN subnet router; both still need approving in the Tailscale admin console.
    services.tailscale = {
      useRoutingFeatures = "server";
      extraSetFlags = [
        "--advertise-exit-node"
        "--advertise-routes=192.168.0.0/24"
      ];
    };

    # Key-only SSH. Paste the public key into keys/sentinel-projects.pub.
    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };
    # No password at all; the SSH key is the only way in, so sudo can't ask for one.
    users.users.${username} = {
      hashedPassword = null;
      openssh.authorizedKeys.keyFiles = [../../../keys/sentinel-projects.pub];
    };
    security.sudo.wheelNeedsPassword = false;

    # Flakes need git to read the repo when rebuilding on the VM.
    programs.git.enable = true;

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    nix.settings.auto-optimise-store = true;
    # Accept closures built elsewhere and pushed with `nixos-rebuild --target-host`.
    nix.settings.trusted-users = [username];

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "26.05"; # Did you read the comment?

    # Same idea as system.stateVersion, for home-manager.
    home-manager.users.${username}.home.stateVersion = "26.05";
  };

  flake.nixosConfigurations.sentinel-projects = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.sentinel-projects
    ];
  };
}
