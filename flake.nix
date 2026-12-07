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

    wallpapers = {
      url = "git+ssh://git@github.com/sora81dev/dotfiles-wallpapers?ref=main";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      zen-browser,
      gazelle,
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
            ./nixos/machines/hp-notebook/hardware-configuration.nix
            ./nixos/configuration.nix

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
        pkgs = nixpkgs.legacyPackages.x86_64-linux;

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
