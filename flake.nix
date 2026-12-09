{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    rust-overlay = {
      type = "github";
      owner = "oxalica";
      repo = "rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    systems = {
      type = "github";
      owner = "nix-systems";
      repo = "default";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      rust-overlay,
      systems,
    }:
    let
      eachSystem = nixpkgs.lib.genAttrs (import systems);
    in
    {
      formatter = eachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system}.extend rust-overlay.overlays.default;
        in
        pkgs.writeShellApplication {
          name = "format";
          runtimeInputs = builtins.attrValues {
            inherit (pkgs) nixfmt fd;
            inherit (pkgs.rust-bin.nightly.latest) rustfmt;
          };
          text = ''
            fd "$@" -t f -e nix -X nixfmt '{}'
            fd "$@" -t f -e rs -X rustfmt '{}'
          '';
        }
      );

      packages = eachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          npins = pkgs.callPackage ./package.nix { };
          default = self.packages.${system}.npins;
        }
      );

      devShells = eachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system}.extend rust-overlay.overlays.default;
        in
        {
          default = pkgs.mkShell {
            inputsFrom = [ self.packages.${system}.default ];
            packages = builtins.attrValues {
              inherit (pkgs)
                rust-analyzer
                clippy
                cargo-nextest
                taplo
                ;
              inherit (pkgs.rust-bin.nightly.latest) rustfmt;
            };
          };
        }
      );
    };
}
