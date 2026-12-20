{
  description = "NixOS and Home Manager configuration of sora81dev";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    gazelle.url = "github:Zeus-Deus/gazelle-tui";

    # Official Nix packaging landed after v1.8.0. Pin the first tag that ships it.
    # Do not set inputs.nixpkgs.follows: Mozc and llama-server are built with
    # Meltype's locked nixpkgs so they can be fetched from meltype.cachix.org.
    meltype.url = "github:meltype/Meltype/v1.9.0-pre.1";

    # Mesa 26.3.2 only. The system nixpkgs pin still has 26.3.0, which is the
    # version SteamVR's Intel encoder bug was reported against.
    mesa-nixpkgs.url = "github:nixos/nixpkgs/a349d4b3ce421fa2a68b233bf13609665ebf0884";

    wallpapers = {
      url = "git+ssh://git@github.com/sora81dev/dotfiles-wallpapers?ref=main";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      gazelle,
      meltype,
      ...
    }@inputs:
    {
      nixosConfigurations = {
        hp-notebook = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";

          specialArgs = {
            inherit inputs;
          };

          modules = [
            ./nixos/machines/hp-notebook

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";

              home-manager.users.sora81dev = {
                imports = [
                  ./nixos/home/shared.nix
                  gazelle.homeModules.gazelle
                ];
              };

              home-manager.extraSpecialArgs = {
                inherit inputs;
                isNixOS = true;
              };
            }
          ];
        };
      };

      homeConfigurations."sora81dev" = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          system = "x86_64-linux";
          overlays = [ meltype.overlays.default ];
        };

        modules = [
          ./nixos/home/shared.nix
          { home.backupFileExtension = "backup"; }
        ];
        extraSpecialArgs = {
          inherit inputs;
          isNixOS = false;
        };
      };
    };
}
