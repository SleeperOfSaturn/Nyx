{
  description = "Nyx";

  inputs = {

    # Standard nixpkgs definition
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-master.url = "github:NixOS/nixpkgs/master";

    # NixOS hardware definition
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    # Home Manager
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Package Management
    nix-flatpak.url = "github:gmodena/nix-flatpak";
    syd.url = "github:sidharthify/syd";
    #pkgit = {
    #  url = "git+https://git.symlinx.net/pkgit";
    #  flake = false;
    #};

    # Application Packages
    durdraw.url = "github:durdraw/durdraw";
    helium-browser.url = "github:AlvaroParker/helium-nix";
    zen-browser.url = "github:youwen5/zen-browser-flake";
    blueferry.url = "github:piercegwang/nix-flake-blueferry";
    blip.url = "github:blip-net/nix";

    # Miscellaneous Packages
    apple-fonts = {
      url = "github:Lyndeno/apple-fonts.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sunshine-virt-display = {
      url = "github:frostplexx/sunshine_virt_display";
      flake = false;
    };

    peek-flake = {
      url = "github:SleeperOfSaturn/peek-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Configurator Packages
    lazyvim-nix.url = "github:pfassina/lazyvim-nix";
    nixcord.url = "github:4evy/nixcord";

    # Pantheon development package set
    pantheon-nixpkgs.url =
      "github:amz-x/nixpkgs/nixos-unstable-pantheon";
  };

  outputs = {
    self,
    nixpkgs,
    nixpkgs-master,
    home-manager,
    lazyvim-nix,
    nix-flatpak,
    peek-flake,
    ...
  } @ inputs: {

    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      specialArgs = {
        inherit inputs;
      };

      modules = [
        ./nixos/configuration.nix
        nix-flatpak.nixosModules.nix-flatpak
        inputs.blueferry.nixosModules.default
        home-manager.nixosModules.home-manager

        {
          nixpkgs.overlays = [
            # Master package set
            (final: prev: {
              master = import nixpkgs-master {
                inherit (final) system config;
              };
            })
        
            (final: prev:
              let
                pantheonFork = import inputs.pantheon-nixpkgs {
                  inherit (final) system config;
                };
              in
              {
                switchboard-plug-useraccounts =
                  pantheonFork.pantheon.switchboard-plug-useraccounts;
              }
            )
          ];
        }

        {
          disabledModules = [
            "services/desktop-managers/pantheon.nix"
          ];
        
          imports = [
            "${inputs.pantheon-nixpkgs}/nixos/modules/services/desktop-managers/pantheon.nix"
          ];
        }

        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "bak";

          home-manager.users.saturn.imports = [
            ./home/home.nix
            lazyvim-nix.homeManagerModules.default
          ];

          home-manager.sharedModules = [
            inputs.nixcord.homeModules.nixcord
          ];

          home-manager.extraSpecialArgs = {
            inherit lazyvim-nix inputs;
          };
        }
      ];
    };
  };
}
