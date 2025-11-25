{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    nix-darwin.url = "github:lnl7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      nix-darwin,
      home-manager,
      ...
    }@inputs:
    let
      inherit (self) outputs;
      inherit (nix-darwin) lib;

      configVars = import ./vars.nix { inherit inputs lib; };

      myPackages = flake-utils.lib.eachDefaultSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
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
        enjin-dev = lib.darwinSystem {
          specialArgs = hostArgs configVars.enjin-dev;
          modules = [
            ./hosts/enjin-dev
          ];
        };

        yellow4 = lib.darwinSystem {
          specialArgs = hostArgs configVars.yellow4;
          modules = [
            ./hosts/yellow4
          ];
        };

        cipher = lib.darwinSystem {
          specialArgs = hostArgs configVars.cipher;
          modules = [
            ./hosts/cipher
          ];
        };
      };

      homeConfigurations = {
        "admin@enjin-dev" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${configVars.enjin-dev.system};
          extraSpecialArgs = hostArgs configVars.enjin-dev;
          modules = [
            ./home/enjin-dev
          ];
        };

        "hass@yellow4" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${configVars.yellow4.system};
          extraSpecialArgs = hostArgs configVars.yellow4;
          modules = [
            ./home/yellow4
          ];
        };

        "hass@cipher" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${configVars.cipher.system};
          extraSpecialArgs = hostArgs configVars.cipher;
          modules = [
            ./home/cipher
          ];
        };
      };
    };
}
