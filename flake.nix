{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    nix-darwin.url = "github:lnl7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      nix-darwin,
      home-manager,
      nix-homebrew,
      homebrew-core,
      homebrew-cask,
      fenix,
      ...
    }@inputs:
    let
      inherit (self) outputs;
      inherit (nix-darwin) lib;

      configVars = import ./vars.nix { inherit inputs lib; };

      myPackages = flake-utils.lib.eachDefaultSystem (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        in
        import ./pkgs { inherit pkgs; }
      );

      hostArgs = configVars: {
        inherit
          inputs
          outputs
          configVars
          home-manager
          nixpkgs
          ;
        myPkgs = myPackages.${configVars.system};
      };

      mkDarwinHost =
        name: configVar:
        lib.darwinSystem {
          specialArgs = hostArgs configVar;
          modules = [
            ./hosts/${name}
            { nixpkgs.config.allowUnfree = true; }
            nix-homebrew.darwinModules.nix-homebrew
            {
              nix-homebrew = {
                enable = true;
                enableRosetta = true;
                user = configVar.user;
                taps = {
                  "homebrew/homebrew-core" = homebrew-core;
                  "homebrew/homebrew-cask" = homebrew-cask;
                };
                mutableTaps = false;
              };
            }
            (
              { config, ... }:
              {
                homebrew.taps = builtins.attrNames config.nix-homebrew.taps;
              }
            )
          ];
        };

      mkHomeConfig =
        hostname: configVar:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = configVar.system;
            config.allowUnfree = true;
          };
          extraSpecialArgs = hostArgs configVar;
          modules = [
            ./home/${hostname}
          ];
        };

    in
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        devShell = (import ./shell.nix { inherit pkgs; }).default;

        packages = myPackages;

      }
    )
    // {
      darwinConfigurations = {
        enjin-dev = mkDarwinHost "enjin-dev" configVars.enjin-dev;
        yellow4 = mkDarwinHost "yellow4" configVars.yellow4;
        yellow13 = mkDarwinHost "yellow13" configVars.yellow13;
        cipher = mkDarwinHost "cipher" configVars.cipher;
      };

      homeConfigurations = {
        "admin@enjin-dev" = mkHomeConfig "enjin-dev" configVars.enjin-dev;
        "hass@yellow4" = mkHomeConfig "yellow4" configVars.yellow4;
        "hass@yellow13" = mkHomeConfig "yellow13" configVars.yellow13;
        "hass@cipher" = mkHomeConfig "cipher" configVars.cipher;
      };
    };
}
