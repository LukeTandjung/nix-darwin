{ ... }:
{
  modules.nixos.tailscale =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    lib.mkIf (config.networking.hostName == "Lukes-Um790") {
      services.tailscale = {
        enable = true;
        # Node-level Serve works with ordinary device sharing. Do not enable
        # Funnel or open a router port for the unauthenticated inference API.
        openFirewall = false;
      };

      systemd.services.tailscale-qwen4-proxy = {
        description = "Tailscale HTTPS proxy for the Qwen4 Basalt API";
        wantedBy = [ "multi-user.target" ];
        after = [
          "tailscaled.service"
          "basalt-qwen4.service"
        ];
        wants = [
          "tailscaled.service"
          "basalt-qwen4.service"
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${pkgs.tailscale}/bin/tailscale serve --bg --https=443 http://127.0.0.1:8080";
          ExecStop = "${pkgs.tailscale}/bin/tailscale serve reset";
        };
      };
    };
}
