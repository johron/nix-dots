{
  description = "Nix Dotfiles with flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=v0.8.0";
    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
    };
    something-x = {
      url = "github:SoaOaoS/something-x";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    onthespot.url = "github:johron/onthespot";
    sops-nix.url = "github:Mic92/sops-nix";

    grieg.url = "github:johron/grieg";
    plis.url = "github:johron/plis";

    dux = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dux-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dux-files = {
      url = "github:duxlabs-dev/dux-files";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helix.url = "github:helix-editor/helix/master";
    helix-plugins = {
      url = "github:maxschipper/helix-plugins-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nix-flatpak,
      ...
    }@inputs:

    let
      lib = inputs.nixpkgs.lib;
      hosts = import ./config/hosts.nix;

      overlays = [
        inputs.helix-plugins.overlays.default
        inputs.helix.overlays.default

        (final: prev: {
          helix = prev.helix.override {
            includeGrammarIf = grammar: grammar.name != "perl";
          };
        })
      ];

      mkHomeConfigurations =
        {
          host,
          nixpkgs,
          home-manager,
          modules ? [ ],
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = host.arch;
            config = {
              allowUnfree = true;
            };
            inherit overlays;
          };
          extraSpecialArgs = { inherit inputs host; };
          modules = [
            ./hosts/${host.dir}/home
          ]
          ++ modules;
        };

      mkNixOSConfigurations =
        {
          host,
          nixpkgs,
          home-manager,
          modules ? [ ],
          overlays ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          system = host.arch;
          specialArgs = {
            inherit inputs host;
          };
          modules = [
            nix-flatpak.nixosModules.nix-flatpak
            ./hosts/${host.dir}/nixos
            { nixpkgs.overlays = overlays; }
            home-manager.nixosModules.home-manager
            inputs.sops-nix.nixosModules.sops
            {
              home-manager.extraSpecialArgs = { inherit inputs host; };
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.users."${host.user}" = import ./hosts/${host.dir}/home;
            }
          ]
          ++ modules;
        };
      mkISOConfiguration = # Build with: nix build .#nixosConfigurations.<hostname>-iso.config.system.build.isoImage
        {
          host,
          nixpkgs,
        }:
        nixpkgs.lib.nixosSystem {
          system = host.arch;
          modules = [
            ./hosts/${host.dir}/iso.nix
            { networking.hostName = "${host.hostname}-iso"; }
          ];
        };
    in
    {
      nixosConfigurations =
        lib.mapAttrs (
          name: host:
          mkNixOSConfigurations {
            inherit host overlays;
            nixpkgs = inputs.nixpkgs;
            home-manager = inputs.home-manager;
          }
        ) hosts
        // lib.mapAttrs' (
          name: host:
          lib.nameValuePair "${host.hostname}-iso" (mkISOConfiguration {
            inherit host;
            nixpkgs = inputs.nixpkgs;
          })
        ) hosts;

      homeConfigurations = lib.mapAttrs' (
        name: host:
        lib.nameValuePair "${host.user}@${host.hostname}" (mkHomeConfigurations {
          inherit host;
          nixpkgs = inputs.nixpkgs;
          home-manager = inputs.home-manager;
        })
      ) hosts;
    };
}
