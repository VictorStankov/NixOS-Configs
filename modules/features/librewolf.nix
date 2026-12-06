{
  self,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.librewolf = {
    config,
    pkgs,
    ...
  }: let
    configDirectory = "${config.home.homeDirectory}/nixos_configs/configs/librewolf";

    # Dark/orange browser theme, built from source since it isn't on AMO
    themeId = "caelus-theme@local";
    theme =
      pkgs.runCommand "librewolf-caelus-theme" {
        nativeBuildInputs = [pkgs.zip];
        passthru.addonId = themeId;
        manifest = builtins.toJSON {
          manifest_version = 2;
          version = "1.0";
          name = "caelus";
          browser_specific_settings.gecko.id = themeId;
          theme.colors = {
            toolbar = "rgb(30, 31, 30)";
            toolbar_text = "rgb(244, 222, 205)";
            frame = "rgb(15, 15, 15)";
            tab_background_text = "rgb(244, 222, 205)";
            toolbar_field = "rgb(15, 15, 15)";
            toolbar_field_text = "rgb(244, 222, 205)";
            tab_line = "rgb(244, 222, 205)";
            popup = "rgb(30, 31, 30)";
            popup_text = "rgb(244, 222, 205)";
            ntp_background = "rgb(15, 15, 15)";
            ntp_text = "rgb(244, 222, 205)";
            tab_loading = "rgb(244, 222, 205)";
          };
        };
        passAsFile = ["manifest"];
      } ''
        cp "$manifestPath" manifest.json
        dst="$out/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}"
        mkdir -p "$dst"
        zip -X "$dst/${themeId}.xpi" manifest.json
      '';
  in {
    programs.librewolf = {
      enable = true;
      # LibreWolf now keeps its profiles under XDG config instead of ~/.librewolf
      configPath = ".config/librewolf/librewolf";

      policies.ExtensionSettings = {
        # Sidebery, the tab bar is hidden in userChrome.css in favour of it
        "{3c078156-979c-498b-8990-85f7987dd929}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/sidebery/latest.xpi";
          installation_mode = "force_installed";
        };
      };

      profiles.default = {
        isDefault = true;

        # Symlinked out of the store so the CSS can be tweaked without a rebuild
        userChrome = config.lib.file.mkOutOfStoreSymlink "${configDirectory}/userChrome.css";
        userContent = config.lib.file.mkOutOfStoreSymlink "${configDirectory}/userContent.css";

        extensions.packages = [theme];

        settings = {
          "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
          # The theme is unsigned and sideloaded into the profile
          "xpinstall.signatures.required" = false;
          "extensions.autoDisableScopes" = 0;
          "extensions.activeThemeID" = themeId;
        };
      };
    };
  };

  flake.nixosModules.librewolf = {
    home-manager.users.${username}.imports = [self.homeModules.librewolf];
  };
}
