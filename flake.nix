{
  description = "Personal nix config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    darwin.url = "github:nix-darwin/nix-darwin/master";
    darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    self,
    darwin,
    nixpkgs,
    home-manager,
    ...
  }: let
    libd = import ./hosts/darwin {inherit inputs;};
  in {
    formatter =
      nixpkgs.lib.genAttrs ["aarch64-darwin" "x86_64-linux" "aarch64-linux"]
      (system: nixpkgs.legacyPackages.${system}.alejandra);

    darwinConfigurations = {
      fq-macbook = libd.mkDarwin {
        system = "aarch64-darwin";
        hostname = "fq-macbook";
        host = "macbook";
        username = "florian";
        domain = "quibel.dev";
        userEmail = "florian@quibel.dev";
        userFullName = "Florian Quibel";
      };

      vl-macbook = libd.mkDarwin {
        system = "aarch64-darwin";
        hostname = "vl-macbook";
        host = "macbook";
        username = "veronique";
        domain = "quibel.dev";
        userEmail = "veronique@quibel.dev";
        userFullName = "Véronique";
      };
    };
  };
}
