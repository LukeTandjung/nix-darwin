{ inputs, ... }:
{
  modules.nixos.desktop-session = { pkgs, ... }: {
    imports = [ inputs.dfiles.nixosModules.dux-files ];

    programs.dux-files = {
      enable = true;
      systemd.enable = true;
    };

    xdg.mime.defaultApplications."inode/directory" = "dev.duxlabs.files.desktop";

    # Display manager when you first login!
    services.displayManager.gdm.enable = false;
    services.displayManager.dms-greeter = {
      enable = true;
      compositor = {
        name = "hyprland";
        customConfig = ''
          env = XCURSOR_SIZE,24
          env = XCURSOR_THEME,Adwaita
          env = HYPRCURSOR_SIZE,24
          env = HYPRCURSOR_THEME,Adwaita

          exec-once = hyprctl setcursor Adwaita 24

          cursor {
            enable_hyprcursor = false
            no_hardware_cursors = 0
          }
        '';
      };
      configHome = "/home/luke";
      logs = {
        save = true;
        path = "/tmp/dms-greeter.log";
      };
    };

    # Prevent greeter Hyprland from probing Flatpak icon paths that dms-greeter cannot access.
    systemd.services.greetd.environment = {
      XCURSOR_PATH = "/run/current-system/sw/share/icons";
      XDG_DATA_DIRS = "/run/current-system/sw/share";
    };

    # Hyprland still probes /var/lib/flatpak icon paths; allow the greeter to traverse them.
    users.users.dms-greeter.extraGroups = [ "users" ];

    # Hyprland
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };

    # Terminal
    environment.sessionVariables.TERMINAL = "tern";

    # Desktop packages
    environment.systemPackages = with pkgs; [
      adwaita-icon-theme
      wl-clipboard
      cliphist
      cava
      imagemagick
      playerctl

      # These are Framework 12 specific settings!
      iio-sensor-proxy
      iio-hyprland
      libinput
    ];

    # xdg portal settings for desktop configuration
    xdg.portal = {
      enable = true;
      xdgOpenUsePortal = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-hyprland
        xdg-desktop-portal-gtk
      ];
    };
  };
}
