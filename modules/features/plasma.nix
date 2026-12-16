{
  self,
  inputs,
  config,
  ...
}: let
  inherit (config) username;
in {
  flake.homeModules.plasma = {config, ...}: let
    # Hidden launchers that the layout-switch global shortcuts below bind to.
    layoutSwitchEntry = name: arg: {
      text = ''
        [Desktop Entry]
        Exec=${config.home.homeDirectory}/bin/layout-switch ${arg}
        Name=${name}
        NoDisplay=true
        StartupNotify=false
        Type=Application
        X-KDE-GlobalAccel-CommandShortcut=true
      '';
      force = true;
    };
  in {
    xdg.dataFile = {
      "applications/net.local.layout-switch.desktop" = layoutSwitchEntry "Layout Switch Main" "en_bg";
      "applications/net.local.layout-switch-2.desktop" = layoutSwitchEntry "Layout Switch Intl" "en_intl";
    };

    programs.plasma = {
      enable = true;
      workspace.lookAndFeel = "org.kde.breezedark.desktop";
      powerdevil.AC.autoSuspend.action = "nothing";
      kscreenlocker = {
        autoLock = true;
        timeout = 5;
      };
      shortcuts = {
        "services/com.mitchellh.ghostty.desktop"._launch = "Meta+Q";
        "services/net.local.layout-switch-2.desktop"._launch = "Ctrl+Shift";
        "services/net.local.layout-switch.desktop"._launch = "Alt+Shift";
        "services/net.local.rofi.desktop"._launch = "Meta";
        "services/vicinae.desktop".toggle = "Meta";
        # Default Meta+Q clashes with the Ghostty launcher above.
        plasmashell."manage activities" = [];
      };
      input.keyboard.numlockOnStartup = "on";
      input.touchpads = [
        {
          enable = true;
          name = "SYNA311D:00 06CB:CFC9 Touchpad";
          vendorId = "06cb";
          productId = "cfc9";
          naturalScroll = true;
        }
      ];
      configFile = {
        kcminputrc."Libinput/1133/49305/Logitech G502 X".PointerAcceleration = "-0.200";
        kcminputrc."Libinput/1133/49305/Logitech G502 X".PointerAccelerationProfile = 1;
        kcminputrc.Mouse.X11LibInputXAccelProfileFlat = true;
        # Keep clipboard history in memory only; don't persist it across sessions.
        klipperrc.General.KeepClipboardContents = false;
        kded5rc.Module-browserintegrationreminder.autoload = false;
        kded5rc.Module-device_automounter.autoload = false;
        kdeglobals.General.BrowserApplication = "brave-browser.desktop";
        kdeglobals.General.DeviceLedsAccentColored = false;
        kdeglobals.General.TerminalApplication = "/usr/bin/ghostty --gtk-single-instance=true";
        kdeglobals.General.TerminalService = "com.mitchellh.ghostty.desktop";
        kwinrc.Effect-overview.BorderActivate = 9;
        kxkbrc.Layout.DisplayNames = ",,";
        kxkbrc.Layout.LayoutList = "us,bg,us";
        kxkbrc.Layout.Options = "";
        kxkbrc.Layout.ResetOldOptions = true;
        kxkbrc.Layout.Use = true;
        kxkbrc.Layout.VariantList = ",phonetic,intl";
        plasma-localerc.Formats.LANG = "en_US.UTF-8";
      };
      dataFile = {
      };
      panels = [
        {
          screen = 0;
          widgets = [
            "org.kde.plasma.kickoff"
            "org.kde.plasma.pager"
            {
              iconTasks = {
                launchers = [
                  "preferred://filemanager"
                  "applications:vesktop.desktop"
                  "applications:brave-browser.desktop"
                ];
                behavior.grouping.method = "none";
              };
            }
            "org.kde.plasma.marginsseparator"
            {
              systemTray = {
                items = {
                  hidden = [
                    "org.kde.plasma.brightness"
                    "org.kde.plasma.devicenotifier"
                    "org.kde.kscreen"
                    "org.kde.plasma.clipboard"
                  ];
                };
              };
            }
            {
              digitalClock = {
                date.format.custom = "dd-MMM-yyyy";
              };
            }
            "org.kde.plasma.showdesktop"
          ];
        }
        {
          screen = 1;
          widgets = [
            "org.kde.plasma.kickoff"
            "org.kde.plasma.pager"
            {
              iconTasks = {
                launchers = [];
                behavior.showTasks.onlyInCurrentScreen = true;
                behavior.grouping.method = "none";
              };
            }
            "org.kde.plasma.marginsseparator"
            "org.kde.plasma.digitalclock"
            "org.kde.plasma.showdesktop"
          ];
        }
      ];
    };
  };

  flake.nixosModules.plasma = {pkgs, ...}: {
    # Enable the X11 windowing system.
    # You can disable this if you're only using the Wayland session.
    services.xserver.enable = true;

    # Enable the KDE Plasma Desktop Environment.
    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;

    users.users.${username}.packages = [pkgs.kdePackages.kate];

    home-manager.users.${username}.imports = [
      inputs.plasma-manager.homeModules.plasma-manager
      self.homeModules.plasma
    ];
  };
}
