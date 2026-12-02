{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.neovim = {
    programs.neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      withRuby = false;
      withPython3 = false;
    };
  };

  flake.nixosModules.neovim = {
    home-manager.users.${username}.imports = [self.homeModules.neovim];
  };
}
