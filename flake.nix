{
  description = "Flipcarbon nix machine";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    colmena = {
      url = "github:zhaofengli/colmena";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, colmena, sops-nix, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
      };
    in
      {
        colmenaHive = colmena.lib.makeHive {
          meta = {
            nixpkgs = pkgs;
          };

          ec2-host = {
            deployment = {
              targetHost = "ip";
              targetPort = 22;
              targetUser = "root";
            };

            imports = [
              sops-nix.nixosModules.sops
              ./amazon-base.nix   # The required AWS configuration
              ./configuration.nix # Your custom configuration
            ];
          };
        };

        devShells.${system}.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            pkgs.nil               # nix lsp server
            pkgs.nixfmt-rfc-style  # nix formatter
            colmena.defaultPackage.${system}
            pkgs.sops
            pkgs.age
          ];

          SOPS_AGE_KEY_FILE = "./age.key";
        };
      };

}
