{
  description = "Craig's configuration flake";

  nixConfig = {
    experimental-features = [ "nix-command flakes pipe-operators" ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    self.submodules = true;
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      nix-darwin,
      agenix,
      self,
    }:
    let
      lib = nixpkgs.lib;
      overlay = import ./overlay.nix;

      forSystem =
        system: systemFn:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ overlay ];
          };
        in
        systemFn {
          inherit
            home-manager
            nixpkgs
            pkgs
            system
            ;
        };

      forEachSystem = systems: systemFn: lib.genAttrs systems (system: forSystem system systemFn);

      macSystem = "aarch64-darwin";
      linuxSystem = "x86_64-linux";

      forAllSystems = forEachSystem [
        macSystem
        linuxSystem
      ];
    in
    {
      darwinModules = {
        bluesnooze = ./modules/darwin/bluesnooze.nix;
      };
      homeManagerModules = {
        autokbisw = ./modules/home-manager/autokbisw.nix;
      };

      lib = (import ./lib lib);

      darwinConfigurations.lakitu = forSystem macSystem (
        {
          home-manager,
          nixpkgs,
          system,
          ...
        }:
        nix-darwin.lib.darwinSystem {
          modules = [
            self.darwinModules.bluesnooze
            (import ./machines/lakitu)

            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.craig = import ./home {
                  backup = {
                    enable = true;
                    enableService = true;
                  };
                };

                # I don't know why, but darwin's specialArgs doesn't propagate
                # through to home-manager, although the docs imply it should.
                extraSpecialArgs = {
                  inherit agenix nixpkgs;
                  flake = self;
                };
              };
            }
          ];

          specialArgs = {
            inherit agenix overlay system;
            flake = self;
          };
        }
      );

      nixosConfigurations = forSystem linuxSystem (
        { home-manager, nixpkgs, ... }:
        {
          chargin-chuck =
            let
              gnomeExtensions = [
                "appindicator"
                "clipboard-history"
                "no-overview"
              ];
            in
            nixpkgs.lib.nixosSystem {
              modules = [
                ./machines/chargin-chuck
                ./modules/nixos/base
                home-manager.nixosModules.home-manager
                {
                  home-manager = {
                    useGlobalPkgs = true;
                    useUserPackages = true;
                    users.craig = import ./home {
                      age.enable = false;
                      backup.enable = false;
                      dconf.enable = true;
                    };

                    extraSpecialArgs = {
                      inherit agenix gnomeExtensions nixpkgs;
                      flake = self;
                    };
                  };
                }
              ];

              specialArgs = {
                inherit gnomeExtensions overlay;
              };
            };

          thwomp = nixpkgs.lib.nixosSystem {
            modules = [
              ./machines/thwomp
              ./modules/nixos/base
              agenix.nixosModules.default
            ];

            specialArgs = { inherit overlay; };
          };
        }
      );

      templates = {
        default = {
          path = ./templates/default;
        };
      };

      formatter = forAllSystems ({ pkgs, ... }: pkgs.nixfmt);
    };
}
