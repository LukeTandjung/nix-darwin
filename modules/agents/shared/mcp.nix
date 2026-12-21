{ lib, ... }:
{
  options.agentSupport.renderMcp = lib.mkOption {
    type = lib.types.functionTo lib.types.raw;
    description = "Render the shared MCP catalogue into each harness format.";
  };
  config.agentSupport.renderMcp =
    { lib, pkgs, servers }:
    let
      forClient =
        client: lib.filterAttrs (_: server: server.enable && builtins.elem client server.clients) servers;
      packagesFor =
        client: forClient client
        |> lib.mapAttrsToList (_: server: server.package)
        |> lib.filter (package: package != null)
        |> lib.unique;
      environmentReference = variable: "\${${variable}}";
      references = lib.mapAttrs (_: environmentReference);
      jsonServer =
        server:
        if server.url != null then
          {
            type = "http";
            inherit (server) url;
          }
          // lib.optionalAttrs (server.headersFrom != { }) {
            headers = references server.headersFrom;
          }
        else
          {
            inherit (server) command args;
            env = server.env // references server.envFrom;
          };
      jsonFor = client: lib.mapAttrs (_: jsonServer) (forClient client);

      # Lisp strings escape quotes/backslashes, not JSON's \n/\t sequences.
      quote = value: "\"${lib.replaceStrings [ "\\" "\"" ] [ "\\\\" "\\\"" ] value}\"";
      quotedList = values: "(${lib.concatMapStringsSep " " quote values})";
      bindings =
        values:
        "(${
          lib.concatStringsSep " " (
            lib.mapAttrsToList (name: variable: "(${quote name} :environment ${quote variable})") values
          )
        })";
      autolithServer =
        name: server:
        let
          # Autolith's transport accepts environment references, not literal values.
          command =
            if server.env == { } then
              server.command
            else
              toString (
                pkgs.writeShellScript "${name}-mcp" ''
                  ${lib.concatStringsSep "\n" (
                    lib.mapAttrsToList (key: value: "export ${key}=${lib.escapeShellArg value}") server.env
                  )}
                  exec ${lib.escapeShellArg server.command} "$@"
                ''
              );
          transport =
            if server.url != null then
              ''
                (:type :http :url ${quote server.url}
                 :headers ${bindings server.headersFrom})
              ''
            else
              ''
                (:type :stdio :command ${quote command}
                 :arguments ${quotedList server.args}
                 :directory :workspace
                 :environment ${bindings server.envFrom})
              '';
        in
        ''
          (:name ${quote name}
           :transport ${transport}
           :required-p nil
           :startup-timeout-seconds ${toString server.autolith.startupTimeoutSeconds}
           :tool-timeout-seconds ${toString server.autolith.toolTimeoutSeconds}
           :approval :${server.autolith.approval}
           :child-tools ${quotedList server.autolith.childTools}${
             lib.optionalString (
               server.autolith.approval == "read-only" && server.autolith.trustedReadOnlyTools != [ ]
             ) "\n :trusted-read-only-tools ${quotedList server.autolith.trustedReadOnlyTools}"
           })
        '';
    in
    {
      inherit forClient packagesFor jsonFor;
      autolithServers = lib.mapAttrsToList autolithServer (forClient "autolith");
    };
}
