{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.zsh = {lib, ...}: {
    programs.zsh = {
      enable = true;

      shellAliases = {
        ll = "ls -la";
        rebuild = "sudo nixos-rebuild switch --flake $(readlink -f /etc/nixos)";
      };

      oh-my-zsh = {
        enable = true;
        theme = "agnoster";
        plugins = ["git"];
      };

      initContent = lib.mkOrder 1500 ''
        function y() {
            local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
            command yazi "$@" --cwd-file="$tmp"
            IFS= read -r -d \'\' cwd < "$tmp"
            [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
            rm -f -- "$tmp"
        }

        export EDITOR=nvim
        eval "$(direnv hook zsh)"
        export PATH=$PATH:~/bin
      '';

      profileExtra = ''
        export PATH=$PATH:~/bin
      '';
    };
  };

  flake.nixosModules.zsh = {pkgs, ...}: {
    programs.zsh.enable = true;
    users.users.${username}.shell = pkgs.zsh;
    home-manager.users.${username}.imports = [self.homeModules.zsh];
  };
}
