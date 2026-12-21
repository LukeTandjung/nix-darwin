{ inputs, ... }:
let
  ninferPackage =
    {
      lib,
      gcc14Stdenv,
      fetchFromGitHub,
      cmake,
      ninja,
      pkg-config,
      cudaPackages_13_1,
      ffmpeg,
      curl,
      makeWrapper,
    }:
    let
      cuda = cudaPackages_13_1;
    in
    gcc14Stdenv.mkDerivation {
      pname = "ninfer";
      version = "0-unstable-2026-10-05";
      src = fetchFromGitHub {
        owner = "Neroued";
        repo = "ninfer";
        rev = "68c54356fd490ab329bd1475d48957f886bb7dd1";
        sha256 = "1ycfaxrsc4ci3niajzxbc61yjcd0riy6z1h53vvspa8j9c0r0mp7";
      };
      nativeBuildInputs = [
        cmake
        ninja
        pkg-config
        cuda.cuda_nvcc
        makeWrapper
      ];
      buildInputs = [
        cuda.cuda_cudart
        cuda.cccl
        cuda.cuda_nvtx
        cuda.libcublas
        ffmpeg
        curl
      ];
      cmakeFlags = [
        "-DCMAKE_BUILD_TYPE=Release"
        "-DCMAKE_CUDA_ARCHITECTURES=120a"
        "-DCMAKE_CUDA_HOST_COMPILER=${gcc14Stdenv.cc}/bin/g++"
        "-DNINFER_BUILD_APPS=ON"
        "-DBUILD_TESTING=OFF"
        "-DNINFER_BUILD_BENCHMARKS=OFF"
      ];
      enableParallelBuilding = true;
      # Upstream has no install target. All frontend resources are in the artifact.
      installPhase = ''
        runHook preInstall
        install -Dm755 apps/ninfer "$out/bin/ninfer"
        install -Dm755 apps/ninfer-serve "$out/bin/ninfer-serve"
        install -Dm755 apps/ninfer-perplexity "$out/bin/ninfer-perplexity"
        install -Dm644 ../LICENSE "$out/share/licenses/ninfer/LICENSE"
        for program in "$out"/bin/*; do
          wrapProgram "$program" --prefix LD_LIBRARY_PATH : /run/opengl-driver/lib
        done
        runHook postInstall
      '';
      meta = {
        description = "Pinned single-RTX-5090 inference engine for v3 NInfer artifacts";
        homepage = "https://github.com/Neroued/ninfer";
        license = lib.licenses.asl20;
        platforms = [ "x86_64-linux" ];
        mainProgram = "ninfer";
      };
    };

  basaltPackage =
    {
      lib,
      gcc14Stdenv,
      fetchFromGitHub,
      cmake,
      ninja,
      pkg-config,
      cudaPackages_13_1,
      python3,
      ffmpeg,
      makeWrapper,
    }:
    let
      cuda = cudaPackages_13_1;
      pythonEnv = python3.withPackages (
        packages: with packages; [
          jinja2
          markupsafe
          numpy
          pillow
          psutil
          pypdf
          pyyaml
          regex
          tqdm
        ]
      );
    in
    gcc14Stdenv.mkDerivation {
      pname = "basalt-qwen4";
      version = "0.7.3";
      src = fetchFromGitHub {
        owner = "jesdga95";
        repo = "basalt";
        rev = "fc721dec25adfb0ea7fb1dcbc2bd05c6508599af";
        hash = "sha256-EIzUCvE1L82L/+sjP4S5af1yfwetSD00Syob8agzgUM=";
      };
      nativeBuildInputs = [
        cmake
        ninja
        pkg-config
        cuda.cuda_nvcc
        makeWrapper
      ];
      buildInputs = [
        cuda.cuda_cudart
        cuda.cccl
        cuda.cuda_nvtx
        cuda.libcublas
        ffmpeg
      ];
      cmakeFlags = [
        "-DCMAKE_BUILD_TYPE=Release"
        "-DCMAKE_CUDA_ARCHITECTURES=120"
        "-DCMAKE_CUDA_HOST_COMPILER=${gcc14Stdenv.cc}/bin/g++"
        "-DBASALT_MODELS=qwen4exp"
        "-DBUILD_TESTING=OFF"
      ];
      enableParallelBuilding = true;
      # Basalt locates its Python server, tools and profiles relative to bin/.
      installPhase = ''
        runHook preInstall
        install -Dm755 ../bin/basalt $out/bin/basalt
        install -Dm755 ../bin/basalt-vision $out/bin/basalt-vision
        cp -r ../serve ../tools ../data $out/
        mkdir -p $out/share/licenses/basalt $out/.venv/bin
        install -m644 ../LICENSE ../THIRD_PARTY_LICENSES $out/share/licenses/basalt/

        ln -s ${pythonEnv}/bin/python $out/.venv/bin/python
        ln -s ${pythonEnv}/bin/python3 $out/.venv/bin/python3
        for program in "$out"/bin/*; do
          wrapProgram "$program" --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ ffmpeg ]}:/run/opengl-driver/lib
        done
        runHook postInstall
      '';
      meta = {
        description = "Pinned RTX 5090 Basalt inference engine for Qwen4 NVFP4";
        homepage = "https://github.com/jesdga95/basalt";
        license = lib.licenses.mit;
        platforms = [ "x86_64-linux" ];
        mainProgram = "basalt";
      };
    };
in
{
  modules.nixos.llm =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      ninfer = pkgs.callPackage ninferPackage { };
      basalt = pkgs.callPackage basaltPackage { };
      modelSwitch = inputs.dms-model-switcher.packages.${pkgs.stdenv.hostPlatform.system}.model-switch;
      # The published Swift pack carries the stock RadixArk DFlash 2 drafter.
      # Replace that section with quant-mind's Swift-fitted DFlash 2 drafter.
      swiftModelBase = pkgs.fetchurl {
        name = "Swift-Qwen4-35B-A3B-NVFP4.basalt";
        url = "https://huggingface.co/ukisai/Swift-Qwen4-35B-A3B-Basalt/resolve/58c4de83f56cf19a454239ab82dc116b0153cccf/Swift-Qwen4-35B-A3B-NVFP4.basalt";
        sha256 = "e8b3afdd3494e4b6230fe15e627bda6fdac972787de7110701f55f3fce307052";
      };
      swiftDflash2Config = pkgs.fetchurl {
        name = "swift-qwen4-dflash2-config.json";
        url = "https://huggingface.co/quant-mind/Swift-Qwen4-35B-A3B-Dflash2-Agent/resolve/5dcb183664c91f07c2ceeab8190d1a47d80e19f3/config.json";
        sha256 = "62812584d0cb5a1824a8141d7996cd546a97df952fe785a8e6e0c07e96a0801f";
      };
      swiftDflash2Weights = pkgs.fetchurl {
        name = "swift-qwen4-dflash2-model.safetensors";
        url = "https://huggingface.co/quant-mind/Swift-Qwen4-35B-A3B-Dflash2-Agent/resolve/5dcb183664c91f07c2ceeab8190d1a47d80e19f3/model.safetensors";
        sha256 = "0aea4af218fe7d7ce29ec34a4e44e1adc3705f9d53cd366ba6b84e8023a5145e";
      };
      swiftDflash2 = pkgs.linkFarm "swift-qwen4-35b-dflash2" [
        {
          name = "config.json";
          path = swiftDflash2Config;
        }
        {
          name = "model.safetensors";
          path = swiftDflash2Weights;
        }
      ];
      swiftPackPython = pkgs.python3.withPackages (packages: [ packages.numpy ]);
      swiftModel = pkgs.runCommand "Swift-Qwen4-35B-A3B-NVFP4-SwiftDFlash2.basalt" {
        nativeBuildInputs = [ swiftPackPython ];
      } ''
        python3 ${basalt}/tools/convert/convert.py --splice ${swiftModelBase} \
          --drafter ${swiftDflash2} --out swift.basalt --workers 4
        mv swift.basalt $out
      '';
      # PaddleOCR-VL still uses llama.cpp; NInfer remains the text-only server.
      llamaCpp =
        (pkgs.llama-cpp.override {
          # Node 26's file-mode test fails on setuid chmod in the Nix sandbox.
          nodejs_latest = pkgs.nodejs_24;
          cudaSupport = true;
          vulkanSupport = true;
          blasSupport = true;
          cpuArchDynamicDispatch = false;
        }).overrideAttrs
          (old: {
            cmakeFlags = old.cmakeFlags ++ [ "-DGGML_NATIVE=ON" ];
            preConfigure = ''
              export NIX_ENFORCE_NO_NATIVE=0
              ${old.preConfigure}
            '';
          });
      paddleOcrModelPath = "/var/lib/llm/models/paddleocr-vl-1.6/PaddleOCR-VL-1.6-GGUF.gguf";
      paddleOcrProjectorPath = "/var/lib/llm/models/paddleocr-vl-1.6/PaddleOCR-VL-1.6-GGUF-mmproj.gguf";
      # Exact artifact used by inference_stack's accepted dflash7-nvfp4 run.
      # Keep the weights out of Git and independent of the experiment directory.
      model = pkgs.fetchurl {
        name = "Swift_1_5_qwen3_8_27b_uncensored_nvfp4.ninfer";
        url = "https://huggingface.co/2beng2/Swift-1.5-Qwen3.8-27B-Uncensored-NVFP4-NInfer/resolve/bc5f15343d55337d067756f40dc524ce6508ba1c/Swift_1_5_qwen3_8_27b_uncensored_nvfp4.ninfer";
        sha256 = "3729a8a74358e0c1e9a729778fa3d44edad8375005594c0bc91a3dc95812354b";
      };
    in
    lib.mkIf (config.networking.hostName == "Lukes-Um790") {
      environment.systemPackages = [
        ninfer
        basalt
        modelSwitch
        llamaCpp
      ];

      users.groups.llm = { };
      users.users = {
        llm = {
          isSystemUser = true;
          group = "llm";
          home = "/var/lib/llm";
        };
        luke.extraGroups = [ "llm" ];
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/llm 0750 llm llm -"
        "d /var/lib/llm/models 0750 llm llm -"
        "d /var/lib/llm/models/paddleocr-vl-1.6 0750 llm llm -"
        "d /var/lib/llm/.cache 0750 llm llm -"
        "d /var/lib/llm/.cache/basalt 0750 llm llm -"
      ];

      # NInfer's Swift-1.5 remains defined below for rollback, but only one large
      # model may occupy the RTX 5090. Swift-Qwen4 is the active local text model.
      systemd.services.basalt-qwen4 = {
        description = "Swift-Qwen4 35B A3B NVFP4 + Swift DFlash2 Basalt server";
        # Started explicitly through model-switch; Off persists across reboots.
        wantedBy = lib.mkForce [ ];
        wants = [ "nvidia-persistenced.service" ];
        after = [
          "network.target"
          "nvidia-persistenced.service"
        ];
        environment = {
          CUDA_DEVICE_ORDER = "PCI_BUS_ID";
          CUDA_VISIBLE_DEVICES = "0";
          HOME = "/var/lib/llm";
          PYTHONUNBUFFERED = "1";
        };

        serviceConfig = {
          Type = "simple";
          User = "llm";
          Group = "llm";
          WorkingDirectory = "/var/lib/llm";
          # PLE, host-backed KV and expert spill use RAM; retain OS headroom.
          MemoryHigh = "48G";
          MemoryMax = "54G";
          MemorySwapMax = 0;
          LimitMEMLOCK = "infinity";
          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = true;
          ReadWritePaths = "/var/lib/llm";
          PrivateTmp = true;
          PrivateDevices = false;
          PrivateNetwork = false;
          ExecStart = lib.concatStringsSep " " [
            "${basalt}/bin/basalt"
            "serve --model ${swiftModel}"
            "--host 127.0.0.1 --port 8080 --alias qwen4-35b-a3b"
            "--allowed-host lukes-um790.tailb693f5.ts.net"
            "--gpu 0"
            "--expert-profile ${basalt}/data/profiles/qwen4exp-40x256.prof"
            "--resident-experts"
            "--kv int8 --kv-resident 20480"
            "--ple-io ram"
            "--vision dynamic"
            "--prompt-cache 1"
            "--max-context 524288 --max-running 1"
            "--vram-reserve-mib 6144 --ram-reserve-mib 8192"
            "--spec 8 --drafter dflash2"
          ];
          Restart = "on-failure";
          RestartSec = 10;
          TimeoutStopSec = 120;
        };
      };

      systemd.services.paddle-ocr = {
        description = "PaddleOCR-VL 1.6 OpenAI-compatible vision server";
        wantedBy = [ "multi-user.target" ];
        wants = [ "nvidia-persistenced.service" ];
        after = [
          "network.target"
          "nvidia-persistenced.service"
        ];
        environment.CUDA_VISIBLE_DEVICES = "0";

        serviceConfig = {
          Type = "simple";
          User = "llm";
          Group = "llm";
          WorkingDirectory = "/var/lib/llm";
          MemoryHigh = "40G";
          MemoryMax = "48G";
          MemorySwapMax = 0;
          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = true;
          PrivateTmp = true;
          # Keep NVIDIA devices and the host's localhost endpoint accessible.
          PrivateDevices = false;
          PrivateNetwork = false;
          ExecStart = lib.concatStringsSep " " [
            "${llamaCpp}/bin/llama-server"
            "--host 127.0.0.1 --port 8081"
            "--model ${paddleOcrModelPath}"
            "--mmproj ${paddleOcrProjectorPath}"
            "--alias paddleocr-vl-1.6"
            "--n-gpu-layers 999 --parallel 1"
            "--ctx-size 8192 --flash-attn on"
            "--jinja --temp 0"
          ];
          Restart = "on-failure";
          RestartSec = 10;
          TimeoutStopSec = 120;
        };
      };

      systemd.services.ninfer = {
        description = "Swift-1.5 NInfer OpenAI-compatible inference server";
        # Keep this service available for manual rollback without competing for VRAM.
        wantedBy = lib.mkForce [ ];
        wants = [ "nvidia-persistenced.service" ];
        after = [
          "network.target"
          "nvidia-persistenced.service"
        ];
        environment.CUDA_VISIBLE_DEVICES = "0";

        serviceConfig = {
          Type = "simple";
          User = "llm";
          Group = "llm";
          WorkingDirectory = "/var/lib/llm";
          # Host RAM limits do not cap VRAM; the engine's KV budget is explicit below.
          MemoryHigh = "40G";
          MemoryMax = "48G";
          MemorySwapMax = 0;
          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = true;
          PrivateTmp = true;
          # Keep NVIDIA devices and the host's localhost endpoint accessible.
          PrivateDevices = false;
          PrivateNetwork = false;
          # NVFP4 KV / DFlash2 K7 profile with single-session capacity. CUDA graphs stay enabled;
          # vision stays disabled. Use the artifact's template, not the frozen
          # benchmark template. Prefix reuse is enabled by default; allow 8 GiB
          # of host backing for retained/paused contexts, not active-attention KV offload.
          ExecStart = lib.concatStringsSep " " [
            "${ninfer}/bin/ninfer-serve"
            "${model}"
            "--host 127.0.0.1 --port 8080"
            "--model-id swift-1.5"
            "--max-context 65536 --kv-capacity 65536"
            "--max-concurrency 1 --max-pending-requests 1"
            "--prefill-chunk 1024 --kv-dtype nvfp4"
            "--host-context-mib 8192 --device-state-slots 0"
            "--temperature 1 --top-p 0.95 --top-k 20 --min-p 0"
            "--presence-penalty 1.5 --frequency-penalty 0"
            "--default-max-tokens 32768 --preserve-thinking"
            "--spec dflash2 --draft-tokens 7 --lm-head-draft"
          ];
          Restart = "on-failure";
          RestartSec = 10;
          TimeoutStopSec = 120;
        };
      };
    };
}
