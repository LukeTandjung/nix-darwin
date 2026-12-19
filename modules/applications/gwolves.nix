{ inputs, ... }:
{
  modules.nixos.gwolves =
    { config, lib, pkgs, ... }:
    lib.mkIf (config.networking.hostName == "Lukes-Um790") {
      environment.systemPackages = [
        inputs.xmMicAudioFix.packages.${pkgs.stdenv.hostPlatform.system}.gwolves
      ];

      # Let the logged-in desktop user open G-Wolves hidraw nodes for WebHID/gwolves.
      services.udev.extraRules = ''
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="33e4", TAG+="uaccess", RUN{builtin}+="uaccess"
      '';
    };
}
