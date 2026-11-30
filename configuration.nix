# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  config,
  pkgs,
  pkgs-stable,
  inputs,
  ...
}: {
  imports = [
    # Machine-specific output of `nixos-generate-config`, gitignored (see nixos-init).
    # Only visible to `--flake path:...` rebuilds, which don't filter by git.
    ./hardware-configuration.nix
    inputs.awsvpnclient.nixosModules.default
    ./modules/safenet.nix
  ];

  programs.awsvpnclient.enable = true;
  services.resolved.enable = true;

  # NetBird client daemon plus the tray UI; join with `netbird up`.
  services.netbird.enable = true;
  services.netbird.ui.enable = true;

  # Rootless so Docker's bridges live in their own network namespace; on the host
  # they show up as new LANs and make the AWS VPN client drop its sessions.
  virtualisation.docker.enable = false;
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };

  virtualisation.virtualbox.host.enable = true;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Don't throttle processes that take split-lock traps; Ubisoft games
  # (e.g. AC Black Flag Resynced) hit them constantly and appear to hang.
  boot.kernel.sysctl."kernel.split_lock_mitigate" = 0;

  # Turn NumLock on in the initrd console (e.g. for the LUKS unlock prompt).
  boot.initrd.systemd.extraBin.setleds = "${pkgs.kbd}/bin/setleds";
  boot.initrd.systemd.services.numlock-on = {
    description = "Enable NumLock on the console";
    wantedBy = ["initrd.target"];
    before = ["systemd-cryptsetup@.service"];
    unitConfig.DefaultDependencies = false;
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "/bin/sh -c 'for tty in /dev/tty[1-6]; do setleds -D +num < \"$tty\" > \"$tty\" 2>&1; done'";
    };
  };

  # Extra NTFS drives; nofail so boot continues if one is missing.
  fileSystems."/home/vstankov/mnt/steam-drive" = {
    device = "/dev/disk/by-uuid/6E6CC8EE6CC8B25F";
    fsType = "ntfs";
    options = ["defaults" "nofail" "uid=1000" "gid=1000" "umask=022"];
  };

  fileSystems."/home/vstankov/mnt/ssd-games" = {
    device = "/dev/disk/by-uuid/DC0A8FCC0A8FA25E";
    fsType = "ntfs";
    options = ["defaults" "nofail" "uid=1000" "gid=1000" "umask=022"];
  };

  networking.hostName = "vstankov"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Sofia";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "bg_BG.UTF-8";
    LC_IDENTIFICATION = "bg_BG.UTF-8";
    LC_MEASUREMENT = "bg_BG.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "bg_BG.UTF-8";
    LC_NUMERIC = "bg_BG.UTF-8";
    LC_PAPER = "bg_BG.UTF-8";
    LC_TELEPHONE = "bg_BG.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # programs.hyprland.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Brother DCP-L2530DW on the LAN, driverless via IPP Everywhere.
  hardware.printers = {
    ensurePrinters = [
      {
        name = "Brother_DCP-L2530DW";
        location = "Home";
        description = "Brother DCP-L2530DW";
        deviceUri = "ipp://192.168.0.136/ipp/print";
        model = "everywhere";
        ppdOptions = {
          PageSize = "A4";
        };
      }
    ];
    ensureDefaultPrinter = "Brother_DCP-L2530DW";
  };

  # Scanning on the same Brother, driverless via eSCL (sane-airscan).
  # Avahi isn't running, so the device is declared statically; this file
  # comes after sane-airscan and overrides its default airscan.conf.
  hardware.sane = {
    enable = true;
    extraBackends = [
      pkgs.sane-airscan
      (pkgs.writeTextFile {
        name = "airscan-brother";
        destination = "/etc/sane.d/airscan.conf";
        text = ''
          [devices]
          "Brother DCP-L2530DW" = http://192.168.0.136/eSCL, eSCL
        '';
      })
    ];
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.vstankov = {
    isNormalUser = true;
    shell = pkgs.zsh;
    description = "Victor Stankov";
    extraGroups = ["networkmanager" "wheel" "scanner" "lp" "vboxusers"];
    packages = with pkgs; [
      kdePackages.kate
      kdePackages.skanpage
      #  thunderbird
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Steam needs 32-bit graphics drivers, which this also enables.
  programs.steam.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = ["nix-command" "flakes"];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    direnv
    nix-direnv

    btop
    yazi
    ghostty
    python315
    uv
    docker
    docker-compose
    gnumake

    alejandra

    # Needed for hyprland?
    kitty

    claude-code
    pkgs-stable.azure-cli

    pkgs-stable.anydesk

    # Installed system-wide so its polkit action gets registered
    (callPackage ./pkgs/voltius.nix {})
  ];

  programs.zsh.enable = true;

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib # libstdc++, libgcc_s
      zlib
      openssl
    ];
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [25565 8100 53317];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
