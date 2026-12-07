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
        pkgs.runCommand "sunbird-loader-0.7.2"
          {
            version = "0.7.2";
            src = pkgs.fetchurl {
              url = "https://github.com/sunbird-tools/sunbird/releases/download/v0.7.2/libphoenix-linux-x86_64.so";
              hash = "sha256-hfap/6JqUrynlUGTuF1T8G3JWeLfM23AZhaIHlByaz8=";
            };
          }
          ''
            install -Dm555 "$src" "$out/lib/libphoenix.so"
          '';
      phoenixContents =
        pkgs.runCommand "phoenix-2.0.1-contents"
          {
            src = pkgs.fetchurl {
              url = "https://development.dl2.discordapp.net/distro/phoenix/development/linux/x64/2.0.1/full.distro";
              hash = "sha256-HBLOjhvHxbapC8wt4s+F9R3gOUfHZTjxF+Q3zo+lI9c=";
            };
            nativeBuildInputs = [ pkgs.brotli ];
          }
          ''
            mkdir -p "$out/usr"
            brotli -dc "$src" | tar -x -C "$out/usr" --strip-components=1 files
            cat > "$out/AppRun" <<'APP_RUN'
            #!/bin/sh
            exec "$(dirname "$0")/usr/bin/discord-phoenix" "$@"
            APP_RUN
            chmod +x "$out/AppRun"
          '';
      phoenix =
        (inputs.sunbird-nix.packages.${system}.phoenix.override {
          contentsOverride = phoenixContents;
        }).overrideAttrs
          (_: {
            version = "2.0.1";
          });
      sunbirdPackage = inputs.sunbird-nix.packages.${system}.sunbird.override {
        inherit phoenix;
        sunbird-loader = sunbirdLoader;
      };
      pluginStdDeps = pkgs.rustPlatform.fetchCargoVendor {
        name = "plugin-rust-std-deps";
        src = inputs.sunbird.inputs.fenix.packages.${system}.latest.rust-src;
        cargoRoot = "lib/rustlib/src/rust/library";
        hash = "sha256-l2p6tJTG+SWjn8Aw5WA6jKKWT/FKIAVPW2+K1f4OU0g=";
      };
      pluginBundle = inputs.sunbird.packages.${system}.plugins.overrideAttrs (_: {
        cargoDeps = pkgs.symlinkJoin {
          name = "cargo-vendor-dir";
          paths = [
            (pkgs.rustPlatform.importCargoLock { lockFile = "${inputs.sunbird}/plugins/Cargo.lock"; })
            "${pluginStdDeps}/source-registry-0"
          ];
        };
        buildPhase = ''
          runHook preBuild
          "$PLUGIN_PACK" plugins/desktop-themes --out web/plugins
          runHook postBuild
        '';
      });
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
