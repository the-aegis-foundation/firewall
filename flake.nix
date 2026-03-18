{
  description = "Aegis - cross-platform host-based intrusion prevention engine";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        rust = pkgs.rustChannels.stable.rust;

      in
      {
        devShell = pkgs.mkShell {
          buildInputs = [
            rust
            pkgs.pkg-config
            pkgs.openssl
            pkgs.cacert
            pkgs.git
            pkgs.gcc
          ];

          shellHook = ''
            export RUST_BACKTRACE=1
          '';
        };
        packages.aegisDaemon = pkgs.rustPlatform.buildRustPackage {
          pname = "aegis-daemon";
          version = "0.1.0";

          src = ./src/daemon;
          cargoLock = ./Cargo.lock;

          nativeBuildInputs = [ pkgs.pkg-config pkgs.openssl ];
          RUSTFLAGS = "-C target-cpu=native";
        };
        packages.aegisCli = pkgs.rustPlatform.buildRustPackage {
          pname = "aegis-cli";
          version = "0.1.0";

          src = ./src/cli;
          cargoLock = ./Cargo.lock;

          nativeBuildInputs = [ pkgs.pkg-config pkgs.openssl ];
          RUSTFLAGS = "-C target-cpu=native";
        };

        packages.default = self.packages.${system}.aegisDaemon;
      });
}
