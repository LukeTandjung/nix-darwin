flake@{ ... }:
let
  recipe =
    { lib, buildNpmPackage, fetchurl, makeWrapper, nodejs_22 }:
    buildNpmPackage {
      pname = "pen-cli";
      version = "0.3.25";

      src = fetchurl {
        url = "https://registry.npmjs.org/@pen.dev/cli/-/cli-0.3.25.tgz";
        hash = "sha512-lu+yOEIZIBmmf/aLviQzbkmSKoKcvfUwMIFs/5hnIHliNj1xV9h/jxpOF4Nrfh5tVDZm2NxZNXqvPKdsiU8BrQ==";
      };
      nodejs = nodejs_22;

      # Use the published compiled runtime, not the upstream development task graph.
      # The pruned lockfile omits optional native Claude/Codex agent binaries the
      # Tern plugin does not use, while keeping sharp for Linux x64 and Darwin arm64.
      postPatch = ''
        cp ${./package.json} package.json
        cp ${./package-lock.json} package-lock.json
      '';
      npmDepsHash = "sha256-9j7D1rECgg05tJviba1PkiyMmFPlII7SfG6buQenJ2M=";
      npmFlags = [ "--ignore-scripts" ];
      dontNpmBuild = true;
      nativeBuildInputs = [ makeWrapper ];

      installPhase = ''
        runHook preInstall

        mkdir -p "$out/lib/pen-cli" "$out/bin"
        cp -r dist node_modules package.json "$out/lib/pen-cli/"
        for command in pen pencil; do
          makeWrapper ${nodejs_22}/bin/node "$out/bin/$command" \
            --add-flags "$out/lib/pen-cli/dist/index.mjs"
        done

        runHook postInstall
      '';

      doInstallCheck = true;
      installCheckPhase = ''
        runHook preInstallCheck
        export HOME="$TMPDIR"
        mkdir -p "$HOME"
        "$out/bin/pen" version
        runHook postInstallCheck
      '';

      meta = {
        description = "pen.dev CLI for .pen design files";
        homepage = "https://pen.dev";
        license = lib.licenses.unfree;
        mainProgram = "pen";
        platforms = [ "x86_64-linux" "aarch64-darwin" ];
      };
    };
in
{
  builders.pen_cli = pkgs: pkgs.callPackage recipe { };
  perSystem = { pkgs, ... }: { packages.pen_cli = flake.config.builders.pen_cli pkgs; };
}
