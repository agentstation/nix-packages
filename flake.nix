{
  description = "AgentStation CLI tools";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        
        pocket = pkgs.callPackage ./packages/pocket { };
        tydirium = pkgs.callPackage ./packages/tydirium { };
      in
      {
        packages = {
          inherit pocket tydirium;
          default = pocket;
        };

        # For backwards compatibility
        defaultPackage = self.packages.${system}.default;

        # Allow running directly with `nix run`
        apps = {
          pocket = flake-utils.lib.mkApp {
            drv = pocket;
            name = "pocket";
          };
          tydirium = flake-utils.lib.mkApp {
            drv = tydirium;
            name = "tydirium";
          };
          default = self.apps.${system}.pocket;
        };

        # Development shell for working on these packages
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            nixpkgs-fmt
            nil
            go
            dig
          ];
        };
      });
}