{ ... }:
{
  modules.nixos.tailscale =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      tailscale = lib.getExe pkgs.tailscale;
      waitForTailscale = pkgs.writeShellScript "wait-for-tailscale" ''
        for _ in {1..60}; do
          if ${tailscale} status --json 2>/dev/null |
            ${lib.getExe pkgs.jq} -e '.BackendState == "Running"' >/dev/null; then
            exit 0
          fi
          sleep 1
        done
        echo "Tailscale did not reach Running state within 60 seconds" >&2
        exit 1
      '';
    in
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
        after = [ "tailscaled.service" ];
        requires = [ "tailscaled.service" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStartPre = waitForTailscale;
          ExecStart = "${tailscale} serve --bg --https=443 http://127.0.0.1:8080";
          ExecStop = "${tailscale} serve reset";
        };
      };
    };
}
