{inputs, ...}: {
  # Adds the flake.homeModules option.
  imports = [inputs.home-manager.flakeModules.home-manager];
}
