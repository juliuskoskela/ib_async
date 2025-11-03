# Traditional Nix derivation for backwards compatibility
# For modern usage, prefer using flake.nix
{ lib
, pkgs ? import <nixpkgs> { }
, poetry2nix ? pkgs.poetry2nix or (import (pkgs.fetchFromGitHub {
    owner = "nix-community";
    repo = "poetry2nix";
    rev = "2025.01";
    sha256 = lib.fakeSha256;
  }) { inherit pkgs; })
}:

let
  inherit (poetry2nix.lib.mkPoetry2Nix { inherit pkgs; }) mkPoetryApplication;
in

mkPoetryApplication {
  projectDir = ./.;
  preferWheels = true;

  meta = with lib; {
    description = "Python sync/async framework for Interactive Brokers API";
    homepage = "https://github.com/ib-api-reloaded/ib_async";
    license = licenses.bsd2;
    maintainers = [ ];
    platforms = platforms.unix;
  };
}
