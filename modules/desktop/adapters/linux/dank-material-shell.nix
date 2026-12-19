{ inputs, ... }:
{
  modules.hjem.dank-material-shell = { pkgs, lib, osConfig, theme, config, ... }:
    let
          settings = {
            # The custom theme file is generated from our shared palette.
            fontFamily = "IBM Plex Sans";
            monoFontFamily = "IBM Plex Sans";
            configVersion = 28;
            radiusStrength = 19;
            widgetBackgroundColor = "s";
            barElevationEnabled = false;
            barInsetPaddingShared = 4;
            barInsetPaddingSyncAll = true;
            launcherLogoMode = "os";
            launcherLogoColorOverride = "primary";
            builtInPluginSettings = {
              dms_settings_search.trigger = "?";
              dms_clipboard_search.trigger = "cb";
              dms_power.trigger = "pw";
              dms_qr_generator.trigger = "qrg";
            };
            barConfigs = [
              {
                id = "default";
                name = "Main Bar";
                island = true;
                islandPalette = "dim";
                islandHomeLayout = [
                  {
                    id = "media";
                    enabled = true;
                  }
                  {
                    id = "clock";
                    enabled = true;
                  }
                  {
                    id = "weather";
                    enabled = true;
                  }
                  {
                    id = "notifications";
                    enabled = true;
                  }
                ];
                followInterfaceStyle = true;
                enabled = true;
                position = 0;
                screenPreferences = [ "all" ];
                showOnLastDisplay = true;
                leftWidgets = [
                  "launcherButton"
                  {
                    id = "workspaceSwitcher";
                    showWorkspaceApps = false;
                    showWorkspaceName = false;
                    showWorkspaceIndex = false;
                    workspaceFocusedBorderEnabled = false;
                    workspaceAppIconSizeOffset = 0;
                    showOccupiedWorkspacesOnly = false;
                    enabled = true;
                  }
                  "focusedWindow"
                ];
                centerWidgets = [
                  "music"
                  "clock"
                  "weather"
                ];
                rightWidgets = [
                  "systemTray"
                  "cpuUsage"
                  "mpvpaperWallpaper"
                  "notificationButton"
                  {
                    id = "battery";
                    enabled = true;
                  }
                  {
                    id = "deviceSettings";
                    enabled = true;
                  }
                  {
                    id = "modelSwitcher";
                    enabled = true;
                  }
                  "controlCenterButton"
                ];
                spacing = 4;
                innerPadding = 4;
                bottomGap = 0;
                transparency = 1;
                widgetTransparency = 1;
                squareCorners = false;
                noBackground = false;
                gothCornersEnabled = false;
                gothCornerRadiusOverride = false;
                gothCornerRadiusValue = 12;
                borderEnabled = false;
                borderColor = "surfaceText";
                borderOpacity = 1;
                borderThickness = 1;
                fontScale = 1;
                autoHide = false;
                autoHideDelay = 250;
                openOnOverview = false;
                visible = true;
                popupGapsAuto = true;
                popupGapsManual = 4;
                widgetPadding = 8;
                barInsetPadding = 4;
                maximizeWidgetText = false;
                maximizeWidgetIcons = false;
                shadowIntensity = 0;
                attachToScreenEdge = false;
                islandFloating = false;
                islandAlongOffset = 0;
                widgetStyle = "pills";
                iconScale = 1;
                islandReserveThickness = 40;
                islandCompactThickness = 30;
                islandHomeCompactTight = false;
              }
            ];
          };
          session = {
            configVersion = 6;
            isLightMode = false;
            wallpaperCyclingEnabled = true;
            wallpaperCyclingInterval = 1800;
            nightModeEnabled = true;
            nightModeAutoEnabled = true;
            nightModeStartHour = 21;
            themeModeAutoEnabled = false;
            themeModeStartHour = 22;
            weatherLocation = "London, UK";
            weatherCoordinates = "51.5074,-0.1278";
            # Launcher history is runtime state, not a declarative preference.
          };

      dms = inputs.dankMaterialShell.lib.mkDmsShell pkgs;
      dsearch = inputs.dsearch.packages.${pkgs.stdenv.hostPlatform.system}.default;
      plugins = inputs.dms-plugin-registry.packages.${pkgs.stdenv.hostPlatform.system};
      xmPackages = inputs.xmMicAudioFix.packages.${pkgs.stdenv.hostPlatform.system};
      modelSwitcherPackages = inputs.dms-model-switcher.packages.${pkgs.stdenv.hostPlatform.system};
      selectedPlugins = [ "powerUsagePlugin" ]
        ++ lib.optional (osConfig.networking.hostName == "Lukes-Um790") "mpvpaperWallpaper";
      dmsColors = variant: with variant.colors; {
        name = variant.name; primary = base0D; primaryText = base00; primaryContainer = base0C;
        secondary = base0E; surface = base01; surfaceText = base05; surfaceVariant = base02;
        surfaceVariantText = base04; surfaceTint = base0D; background = base00;
        backgroundText = base05; outline = base03; surfaceContainer = base01;
        surfaceContainerHigh = base02; surfaceContainerHighest = base03; error = base08;
        warning = base0A; info = base0C;
      };
      customTheme = theme.variants
        |> lib.mapAttrs (_: variant: dmsColors variant)
        |> (pkgs.formats.json { }).generate "dms-kanagawa.json";
    in {
      packages = [ dms dsearch xmPackages.xm pkgs.quickshell pkgs.glib pkgs.networkmanager pkgs.matugen pkgs.cava pkgs.coreutils pkgs.util-linux ];
      xdg.config.files = {
        "dfiles/ui-settings.json" = {
          clobber = true;
          source = (pkgs.formats.json { }).generate "dfiles-ui-settings.json" {
            colorSource = "custom";
            customThemeFile = customTheme;
            themeMode = if session.isLightMode then "light" else "dark";
            radiusStrength = settings.radiusStrength;
          };
        };
        "DankMaterialShell/settings.json" = {
          clobber = true;
          source = (pkgs.formats.json { }).generate "dms-settings.json" (settings // {
            currentThemeName = "custom";
            customThemeFile = customTheme;
            popupTransparency = 1.0;
            dockTransparency = 1.0;
          });
        };
      } // lib.genAttrs (map (name: "DankMaterialShell/plugins/${name}") selectedPlugins)
        (path: { source = plugins.${lib.last (lib.splitString "/" path)}; }) // {
        "DankMaterialShell/plugins/deviceSettings".source = xmPackages.dms-plugin;
        "DankMaterialShell/plugins/modelSwitcher".source = modelSwitcherPackages.dms-plugin;
        "wireplumber/wireplumber.conf.d/51-bt-calls.conf".source = "${inputs.xmMicAudioFix}/51-bt-calls.conf";
      };
      xdg.state.files."DankMaterialShell/session.json" = {
        clobber = true;
        source = (pkgs.formats.json { }).generate "dms-session.json" session;
      };
      activationScripts.device-settings = ''
        ${dms}/bin/dms ipc call plugins enable deviceSettings >/dev/null 2>&1 || true
        ${dms}/bin/dms ipc call plugins enable modelSwitcher >/dev/null 2>&1 || true
        ${pkgs.python3}/bin/python3 - \
          ${lib.escapeShellArg "${config.xdg.config.directory}/DankMaterialShell/plugin_settings.json"} \
          ${lib.escapeShellArg "${xmPackages.xm}/bin/xm"} \
          ${lib.escapeShellArg "${xmPackages.gwolves}/bin/gwolves"} <<'PY'
        import json
        import os
        import pathlib
        import sys
        import tempfile

        target = pathlib.Path(sys.argv[1])
        try:
            settings = json.loads(target.read_text())
        except FileNotFoundError:
            settings = {}
        if not isinstance(settings, dict):
            raise TypeError(f"{target} must contain a JSON object")
        settings.pop("dankKDEConnect", None)
        settings.pop("vpn", None)
        legacy = settings.pop("xmHeadset", None)
        device_settings = settings.setdefault("deviceSettings", {})
        if not isinstance(device_settings, dict):
            raise TypeError(f"{target}: deviceSettings must be a JSON object")
        if isinstance(legacy, dict):
            for key, value in legacy.items():
                device_settings.setdefault(key, value)
        elif legacy is not None:
            raise TypeError(f"{target}: xmHeadset must be a JSON object")
        device_settings["enabled"] = True
        for key, path in (("xmPath", sys.argv[2]), ("gwolvesPath", sys.argv[3])):
            current = device_settings.get(key)
            if not isinstance(current, str) or not current.strip() or current.startswith("/nix/store/"):
                device_settings[key] = path
        target.parent.mkdir(parents=True, exist_ok=True)
        fd, temporary = tempfile.mkstemp(prefix=".device-settings-", dir=target.parent)
        try:
            with os.fdopen(fd, "w") as output:
                json.dump(settings, output, indent=2)
                output.write("\n")
                output.flush()
                os.fsync(output.fileno())
            os.chmod(temporary, target.stat().st_mode if target.exists() else 0o600)
            os.replace(temporary, target)
        finally:
            if os.path.exists(temporary):
                os.unlink(temporary)
        PY
      '';
      systemd.services.dsearch = {
        description = "dsearch - Fast filesystem search service";
        wantedBy = [ "default.target" ];
        after = [ "network.target" ];
        serviceConfig = {
          Type = "simple";
          ExecStart = "${dsearch}/bin/dsearch serve";
          Restart = "on-failure";
          RestartSec = "5s";
          StandardOutput = "journal";
          StandardError = "journal";
          SyslogIdentifier = "dsearch";
          TimeoutStopSec = "30s";
        };
      };
    };
}
