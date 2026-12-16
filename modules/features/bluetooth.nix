{
  flake.nixosModules.bluetooth = {
    # Enable Bluetooth; Plasma's BlueDevil provides the UI.
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
  };
}
