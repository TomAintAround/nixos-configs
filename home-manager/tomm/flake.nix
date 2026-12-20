{
  description = "Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOs/nixpkgs/nixos-unstable";

    # TODO: remove this when not needed
    upToDate.url = "github:NixOs/nixpkgs/nixos-unstable";

    # TODO: remove this when not needed
    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # firefox-addons = {
    #   url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    upToDate,
    home-manager,
    ...
  } @ inputs: let
    userVars = {
      username = "tomm";
      github = {
        name = "TomAintAround";
        email = "93553698+TomAintAround@users.noreply.github.com";
      };
    };
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      overlays = [
        (import ./overlays)

        (
          final: prev: let
            updatedPackages = [
              "ollama"
              "opencode"
              "stremio-linux-shell"
            ];
          in
            builtins.listToAttrs (
              map (
                pkg: {
                  name = pkg;
                  value = pkgsUpToDate.${pkg};
                }
              )
              updatedPackages
            )
        )
      ];
    };

    pkgsUpToDate = import upToDate {
      inherit system;
      config.allowUnfree = true;
    };

    extraSpecialArgs = {inherit inputs system userVars;};

    mkHome = initialModule:
      home-manager.lib.homeManagerConfiguration {
        inherit pkgs extraSpecialArgs;
        modules = [initialModule];
      };
  in {
    homeConfigurations = {
      "${userVars.username}@desktop" = mkHome ./hosts/desktop.nix;
      "${userVars.username}@laptop" = mkHome ./hosts/laptop.nix;
    };
  };
}
