{
  description = "Luke's Nix Darwin/NixOS System Flake";

  nixConfig = {
    experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];
    trusted-users = [
      "root"
      "luke"
      "luketandjung"
    ];
    extra-substituters = [ "https://nix-community.cachix.org" ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs?ref=nixos-unstable";
    elyoffice = {
      url = "github:ELY-Open-Source/ElyOffice";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sunbird = {
      url = "github:sunbird-tools/sunbird";
    };
    sunbird-nix = {
      url = "github:ardishko/sunbird-nix";
    };
    gulix = {
      url = "github:LukeTandjung/gulix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    omp = {
      url = "github:can1357/oh-my-pi";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tern-pencil-preview = {
      url = "github:LukeTandjung/tern-pencil-preview/4e4993c7b9273429c459d7247fa57d93587fdb96";
      flake = false;
    };
    hjem = {
      url = "github:feel-co/hjem/6b2cc57463bbbac3d7c61206ab365a2c928861a4";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium = {
      url = "github:amaanq/helium-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ublock = {
      url = "github:imputnet/uBlock";
      flake = false;
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    autolith.url = "github:LukeTandjung/autolith/5ed208fc2d56053e213dbfacba260e8318870bad";
    delta = {
      url = "github:zed-industries/delta-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dgop = {
      url = "github:AvengeMedia/dgop";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dankMaterialShell = {
      url = "github:AvengeMedia/DankMaterialShell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dfiles = {
      url = "github:duxlabs-dev/dux-files/v2.1.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-plugin-registry = {
      url = "github:AvengeMedia/dms-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    xmMicAudioFix = {
      url = "github:LukeTandjung/xm-mic-audio-fix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-model-switcher = {
      url = "github:LukeTandjung/dms-model-switcher";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dsearch = {
      url = "github:AvengeMedia/danksearch";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      # Every Nix file in modules/ is a top-level feature module. Importing a
      # feature registers it; core/profiles.nix selects the enabled features.
      imports =
        ./modules
        |> inputs.nixpkgs.lib.filesystem.listFilesRecursive
        |> builtins.filter (path: inputs.nixpkgs.lib.hasSuffix ".nix" (toString path));
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
    };
}
