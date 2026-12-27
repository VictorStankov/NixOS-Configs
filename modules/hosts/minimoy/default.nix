{
  self,
  inputs,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.nixosModules.minimoy = {...}: {
    imports = [
      ./_hardware-configuration.nix

      self.nixosModules.common
      self.nixosModules.plasma
      self.nixosModules.pipewire
      self.nixosModules.bluetooth
      self.nixosModules.printing
      self.nixosModules.initrd-numlock
      self.nixosModules.zsh
      self.nixosModules.git
      self.nixosModules.ssh
      self.nixosModules.dotfiles
      self.nixosModules.packages
      self.nixosModules.bitwarden
      self.nixosModules.discord
      self.nixosModules.work-packages
      self.nixosModules.neovim
      self.nixosModules.vicinae
      self.nixosModules.firefox
      self.nixosModules.librewolf
      self.nixosModules.nix-ld
      self.nixosModules.docker
      self.nixosModules.virtualbox
      self.nixosModules.safenet
      self.nixosModules.tailscale-gui
    ];

    # Bootloader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    networking.hostName = "minimoy"; # Define your hostname.

    # Enable networking
    networking.networkmanager.enable = true;
    services.resolved.enable = true;

    # Open ports in the firewall.
    networking.firewall.allowedTCPPorts = [53317];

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

  flake.nixosConfigurations.minimoy = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.minimoy
    ];
  };
}
