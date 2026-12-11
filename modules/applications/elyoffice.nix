{ inputs, ... }:
{
  modules.nixos.elyoffice = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.elyoffice.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
