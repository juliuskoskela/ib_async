# Development shell for non-flake users
# For modern usage, prefer: nix develop
{ pkgs ? import <nixpkgs> { } }:

let
  poetry2nix = pkgs.poetry2nix or (import (pkgs.fetchFromGitHub {
    owner = "nix-community";
    repo = "poetry2nix";
    rev = "2025.01";
    sha256 = pkgs.lib.fakeSha256;
  }) { inherit pkgs; });

in
import ./nix/devshell.nix {
  inherit pkgs poetry2nix;
}
