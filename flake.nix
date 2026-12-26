{
  description = "My NixOS Configuration";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nur.url = "github:nix-community/NUR";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # nixpkgs の Hyprland に合わせて hyprexpo を自前ビルドする。
    # Hyprland のバージョンが変わったら hyprexpo の hyprpm.toml の commit_pins を見て rev を合わせる。
    # 0.57.2 -> d54a70dcb75bd6812dc4609815e57943eafa8f51
    hyprexpo = {
      url = "github:sandwichfarm/hyprexpo/d54a70dcb75bd6812dc4609815e57943eafa8f51";
      flake = false;
    };
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.spectrum.follows = "";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks-nix = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    twist.url = "github:emacs-twist/twist.nix";
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    melpa = {
      url = "github:melpa/melpa";
      flake = false;
    };
    gnu-elpa = {
      url = "github:elpa-mirrors/elpa";
      flake = false;
    };
    rskk = {
      url = "github:taitan291/rskk";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nvim-habit = {
      url = "github:taitan291/nvim-habit";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    uindows-themes = {
      url = "git+ssh://git@github.com/taitan291/UindowsOS-themes.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    assistant-ui = {
      url = "git+ssh://git@github.com/taitan291/assistant-ui.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    voice-server = {
      url = "git+ssh://git@github.com/taitan291/voice-server.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      imports = [
        inputs.treefmt-nix.flakeModule
        inputs.git-hooks-nix.flakeModule
      ];
      perSystem = {
        config,
        pkgs,
        ...
      }: {
        treefmt = {
          projectRootFile = "flake.nix";
          programs = {
            alejandra.enable = true;
            stylua.enable = true;
            prettier = {
              enable = true;
              includes = ["*.css"];
            };
            shfmt = {
              enable = true;
              includes = ["*.sh" "*.bash" "*.zsh"];
            };
          };
        };
        formatter = config.treefmt.build.wrapper;

        apps = (import ./modules/home/emacs/env.nix {inherit pkgs inputs;}).makeApps {
          lockDirName = "modules/home/emacs/lock";
        };

        pre-commit.settings = {
          hooks = {
            treefmt.enable = true;
          };
        };
        devShells.default = pkgs.mkShell {
          shellHook = ''
            ${config.pre-commit.installationScript}
          '';
        };
      };

      flake = let
        # ホスト名を受け取って nixosSystem を返すヘルパー関数
        Host = host:
          inputs.nixpkgs.lib.nixosSystem {
            specialArgs = {inherit inputs host;};
            modules = [
              ./host/${host}/configuration.nix
              inputs.home-manager.nixosModules.home-manager
              {
                home-manager = {
                  useGlobalPkgs = true;
                  useUserPackages = true;
                  users.taitan.imports = [
                    inputs.nixvim.homeModules.nixvim
                    ./host/${host}/home.nix
                  ];
                  extraSpecialArgs = {inherit inputs host;};
                  backupFileExtension = "bkup";
                };
              }
            ];
          };
      in {
        nixosConfigurations = {
          laptop = Host "laptop";
          desktop = Host "desktop";
          mac = Host "mac";
          wsl = Host "wsl";
          server = Host "server";
        };
        homeModules.nvim = import ./modules/home/nvim/default.nix;
      };
    };
}
