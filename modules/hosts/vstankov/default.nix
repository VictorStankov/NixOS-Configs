{
  self,
  inputs,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.nixosModules.vstankov = {pkgs, ...}: {
    imports = [
      ./_hardware-configuration.nix

      self.nixosModules.common
      self.nixosModules.plasma
      self.nixosModules.pipewire
      self.nixosModules.printing
      self.nixosModules.initrd-numlock
      self.nixosModules.zsh
      self.nixosModules.git
      self.nixosModules.ssh
      self.nixosModules.dotfiles
      self.nixosModules.packages
      self.nixosModules.bitwarden
      self.nixosModules.bluetooth
      self.nixosModules.discord
      self.nixosModules.stremio
      self.nixosModules.bambu-studio
      self.nixosModules.qbittorrent
      self.nixosModules.work-packages
      self.nixosModules.neovim
      self.nixosModules.vicinae
      self.nixosModules.firefox
      self.nixosModules.librewolf
      self.nixosModules.gaming
      self.nixosModules.nix-ld
      self.nixosModules.docker
      self.nixosModules.virtualbox
      self.nixosModules.safenet
      self.nixosModules.tailscale-gui
    ];

    # Bootloader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    boot.kernelPackages = pkgs.linuxPackages_latest;

    # Extra NTFS drives; nofail so boot continues if one is missing.
    # Kernel ntfs3 driver: ntfs-3g (FUSE) broke under heavy Steam update commits.
    fileSystems."/home/${username}/mnt/steam-drive" = {
      device = "/dev/disk/by-uuid/6E6CC8EE6CC8B25F";
      fsType = "ntfs3";
      options = ["defaults" "nofail" "uid=1000" "gid=1000" "umask=022" "prealloc"];
    };

    fileSystems."/home/${username}/mnt/ssd-games" = {
      device = "/dev/disk/by-uuid/DC0A8FCC0A8FA25E";
      fsType = "ntfs3";
      options = ["defaults" "nofail" "uid=1000" "gid=1000" "umask=022" "prealloc"];
    };

    # Cap parallel builds (max 3 × 8 = 24 compiler processes) so large
    # source builds can't exhaust RAM and freeze the system.
    nix.settings.max-jobs = 3;
    nix.settings.cores = 8;

    # Compressed in-RAM swap; also lets systemd-oomd act on memory pressure.
    zramSwap.enable = true;

    networking.hostName = "vstankov"; # Define your hostname.

    # Enable networking
    networking.networkmanager.enable = true;
    services.resolved.enable = true;

    # Open ports in the firewall.
    networking.firewall.allowedTCPPorts = [25565 8100 53317];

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

  flake.nixosConfigurations.vstankov = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.vstankov
    ];
  };
}
