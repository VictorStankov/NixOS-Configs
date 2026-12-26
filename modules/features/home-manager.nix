{
  inputs,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.nixosModules.home-manager = {...}: {
    imports = [inputs.home-manager.nixosModules.home-manager];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.${username} = {
        home.username = username;
        home.homeDirectory = "/home/${username}";
      };
    };
  };
}
