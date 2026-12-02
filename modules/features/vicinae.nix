{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.vicinae = {
    programs.vicinae = {
      # Schema: https://www.vicinae.com/schemas/config.json
      # Default Config: `vicinae config default`

      enable = true;

      systemd = {
        enable = true;
        autoStart = true;
      };
    };
  };

  flake.nixosModules.vicinae = {
    home-manager.users.${username}.imports = [self.homeModules.vicinae];
  };
}
