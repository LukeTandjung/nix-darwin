{ inputs, ... }:
{
  modules.hjem.sunbird =
    {
      lib,
      pkgs,
      theme,
      ...
    }:
    let
      inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux system;
      sunbirdLoader =
        pkgs.runCommand "sunbird-loader-0.8.7"
          {
            version = "0.8.7";
            src = pkgs.fetchurl {
              url = "https://github.com/sunbird-tools/sunbird/releases/download/v0.8.7/libphoenix-linux-x86_64.so";
              hash = "sha256-1jDMrnetupFr+vohsyFXzsV6aSYYzQ1JDnBsc3xcq5w=";
            };
          }
          ''
            install -Dm555 "$src" "$out/lib/libphoenix.so"
          '';
      sunbirdPackage = inputs.sunbird-nix.packages.${system}.sunbird.override {
        sunbird-loader = sunbirdLoader;
      };
      pluginBundle = inputs.sunbird.packages.${system}.plugins;
      sunbirdHome =
        if isDarwin then
          ''"$HOME/Library/Application Support/libdiscord/sunbird"''
        else
          ''"''${XDG_DATA_HOME:-$HOME/.local/share}/discord-phoenix/sunbird"'';
      themeFile = pkgs.writeText "stylix.theme.css" (theme.render ./theme.css.mustache { });
      initialPlugins = pkgs.writeText "sunbird-plugins.json" (
        builtins.toJSON {
          enabled = [ "desktop-themes" ];
          settings."desktop-themes".theme = "file:stylix.theme.css";
        }
      );
      installerPath =
        with pkgs;
        lib.makeBinPath [
          bash
          brotli
          coreutils
          curl
          findutils
          gawk
          gnugrep
          gnused
          gnutar
        ];
    in
    {
      packages = lib.optionals isLinux [ sunbirdPackage ] ++ lib.optionals isDarwin [ pkgs.brotli ];
      files = lib.optionalAttrs isLinux {
        ".local/share/applications/${sunbirdPackage.urlHandler}" = {
          source = "${sunbirdPackage}/share/applications/${sunbirdPackage.urlHandler}";
          clobber = true;
        };
      };
      activationScripts.sunbird = ''
        set -euo pipefail
        sunbird_home=${sunbirdHome}

        ${lib.optionalString isDarwin ''
          export PATH=${lib.escapeShellArg installerPath}:$PATH
          sunbird_installed() {
            { [[ -d /Applications/Sunbird.app ]] || [[ -d "$HOME/Applications/Sunbird.app" ]]; } &&
              { [[ -d "/Applications/Discord Phoenix.app" ]] || [[ -d "$HOME/Applications/Discord Phoenix" ]]; }
          }

          # Sunbird updates its macOS launcher and loader itself.
          if ! sunbird_installed; then
            sh ${inputs.sunbird}/scripts/install-discord.sh
          fi
        ''}

        mkdir -p "$sunbird_home/plugins" "$sunbird_home/themes"
        install -m 644 ${pluginBundle}/plugins/desktop-themes.wasm \
          "$sunbird_home/plugins/desktop-themes.wasm"

        # Sunbird rejects theme symlinks escaping its themes directory.
        install -m 644 ${themeFile} "$sunbird_home/themes/stylix.theme.css"
        if [[ ! -e "$sunbird_home/plugins.json" ]]; then
          install -m 644 ${initialPlugins} "$sunbird_home/plugins.json"
        fi
      '';
    };
}
