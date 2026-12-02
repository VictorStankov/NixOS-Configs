{config, ...}: let
  inherit (config) username;
in {
  flake.nixosModules.printing = {pkgs, ...}: {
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

    users.users.${username} = {
      extraGroups = ["scanner" "lp"];
      packages = [pkgs.kdePackages.skanpage];
    };
  };
}
