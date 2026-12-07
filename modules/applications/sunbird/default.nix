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
      isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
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
      # The official installer needs Brotli to unpack Discord Phoenix.
      packages = [ pkgs.brotli ];
      activationScripts.sunbird = ''
        set -euo pipefail
        export PATH=${lib.escapeShellArg installerPath}:$PATH
        sunbird_home=${sunbirdHome}

        ${
          if isDarwin then
            ''
              sunbird_installed() {
                { [[ -d /Applications/Sunbird.app ]] || [[ -d "$HOME/Applications/Sunbird.app" ]]; } &&
                  { [[ -d "/Applications/Discord Phoenix.app" ]] || [[ -d "$HOME/Applications/Discord Phoenix" ]]; }
              }
            ''
          else
            ''
              sunbird_installed() {
                [[ -x "''${XDG_DATA_HOME:-$HOME/.local/share}/sunbird/sunbird" ]] &&
                  [[ -d "$HOME/.local/opt/discord-phoenix" ]]
              }
            ''
        }

        # Sunbird updates its launcher and loader itself. Reinstall only when
        # either half is absent instead of downloading Phoenix on every rebuild.
        if ! sunbird_installed; then
          sh ${inputs.sunbird}/scripts/install-discord.sh
        fi

        mkdir -p "$sunbird_home/plugins" "$sunbird_home/themes"
        plugin="$sunbird_home/plugins/desktop-themes.wasm"
        if [[ ! -f "$plugin" ]]; then
          curl -fsSL --proto '=https' --proto-redir '=https' \
            https://assets.sunbird.tools/plugins/desktop-themes.wasm \
            -o "$plugin.nix-download"
          mv "$plugin.nix-download" "$plugin"
        fi

        # Sunbird rejects theme symlinks escaping its themes directory.
        install -m 644 ${themeFile} "$sunbird_home/themes/stylix.theme.css"
        if [[ ! -e "$sunbird_home/plugins.json" ]]; then
          install -m 644 ${initialPlugins} "$sunbird_home/plugins.json"
        fi
      '';
    };
}
