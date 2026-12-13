{
  inputs = {
    systems.url = "github:nix-systems/default";
    flake-parts.url = "github:hercules-ci/flake-parts";
    niri.url = "github:epireyn/niri-flake";
    artcraft.url = "github:applicative-systems/artcraft-nix";
    nix-craftapps = {
      url = "github:olafkfreund/nix-craftapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-compat = {
      url = "github:NixOS/flake-compat";
      flake = false;
    };

    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };

    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-compat.follows = "flake-compat";
    };

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-compat.follows = "flake-compat";
      inputs.utils.follows = "flake-utils";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pinecone = {
      url = "github:ElyPrismLauncher/Launcher";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-facter-modules.url = "github:numtide/nixos-facter-modules";

    impermanence = {
      url = "github:nix-community/impermanence";
      inputs.home-manager.follows = "home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
      inputs.flake-compat.follows = "flake-compat";
      inputs.flake-parts.follows = "flake-parts";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix-rekey = {
      url = "github:oddlama/agenix-rekey";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.treefmt-nix.follows = "treefmt-nix";
      inputs.flake-compat.follows = "flake-compat";
    };

    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    vicinae = {
      url = "github:vicinaehq/vicinae";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };

    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.vicinae.follows = "vicinae";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
      inputs.flake-compat.follows = "flake-compat";
    };

    quadlet-nix.url = "github:SEIAROTg/quadlet-nix";

    nixflix = {
      url = "github:kiriwalawren/nixflix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-compat.follows = "flake-compat";
    };

    files = {
      url = "github:mightyiam/files";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.git-hooks.follows = "git-hooks";
      inputs.systems.follows = "systems";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };

    nix-topology = {
      url = "github:oddlama/nix-topology";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };

    noctalia-community-plugins = {
      url = "git+https://github.com/noctalia-dev/community-plugins.git";
      flake = false;
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.systems.follows = "systems";
      inputs.flake-parts.follows = "flake-parts";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };

    paseo.url = "github:getpaseo/paseo";

    pi-pocket = {
      url = "github:TannerMidd/pi-pocket/v0.30.1";
      flake = false;
    };

    ssh-keys-maximousblk = {
      url = "https://github.com/maximousblk.keys";
      flake = false;
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { self, ... }: {
        imports = [
          inputs.treefmt-nix.flakeModule
          inputs.git-hooks.flakeModule

          ./files.nix
          ./nixconf.nix
          ./secrets.nix
          ./topology.nix

          ./homes/parts.nix
          ./hosts/parts.nix
          ./infra/parts.nix
        ];

        systems = [
          "aarch64-linux"
          "x86_64-linux"
        ];

        perSystem = (
          {
            config,
            pkgs,
            system,
            ...
          }:
          let
            pkgx = import ./pkgx { inherit pkgs; };
            modx = import ./modx;
          in
          {
            _module.args.pkgs = import inputs.nixpkgs ({ inherit system; } // self.nixpkgsConfig);
            _module.args.pkgx = pkgx;
            _module.args.modx = modx;

            treefmt.programs.nixfmt = {
              enable = true;
              strict = true;
              width = 160;
            };

            pre-commit.check.enable = false;
            pre-commit.settings.hooks = {
              treefmt.enable = true;
              flake-check = {
                enable = true;
                name = "flake check nobuild";
                entry = "nix flake check --no-build --no-write-lock-file --keep-going";
                pass_filenames = false;
                always_run = true;
              };
            };

            apps.install-git-hooks = {
              type = "app";
              meta.description = "Install git pre-commit hooks";
              program = pkgs.lib.getExe (
                pkgs.writeShellScriptBin "install-git-hooks" ''
                  export PATH=${
                    pkgs.lib.makeBinPath [
                      pkgs.coreutils
                      pkgs.nix
                    ]
                  }:$PATH

                  git_dir="$(${pkgs.lib.getExe pkgs.git} rev-parse --path-format=absolute --git-common-dir)" &&
                    nix-store --realise --indirect --add-root "$git_dir/nix-pre-commit" ${config.pre-commit.settings.package} >/dev/null || exit 1

                  ${config.pre-commit.installationScript}
                ''
              );
            };
            packages.split-commit = pkgx.split-commit.package;
            packages.deploy-rs = inputs.deploy-rs.packages.${system}.default;
            packages.home-manager = inputs.home-manager.packages.${system}.default;
          }
        );
      }
    );
}
