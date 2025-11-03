# Nix Configuration for ib_async

This directory contains the Nix flake configuration for the ib_async Python library.

## Structure

- `flake-module.nix` - Main flake module containing package and devshell definitions
- `treefmt.nix` - Code formatting configuration with treefmt
- `module.nix` - NixOS module for system-wide installation

## Usage

**Note:** `ib_async` is a Python library, not an application. You cannot use `nix run` directly. Instead, include it in a Python environment.

### Building the Package

```bash
# Build the package (creates a Python library package)
nix build .#ib-async

# Or use the default package
nix build
```

### Using the Library

To use `ib_async` in your Python code, create a Python environment with it:

```nix
# shell.nix
{ pkgs ? import <nixpkgs> {} }:

let
  ib-async = (builtins.getFlake (toString ./.)).packages.${pkgs.system}.default;

  pythonEnv = pkgs.python3.withPackages (ps: [
    ib-async
    # Add other Python packages here
  ]);
in
pkgs.mkShell {
  buildInputs = [ pythonEnv ];
}
```

Then run:
```bash
nix-shell
python -c "import ib_async; print(ib_async.__version__)"
```

### Development Shell

Enter the development environment with all tools and dependencies:

```bash
# Enter the dev shell
nix develop

# Run a command in the dev shell without entering it
nix develop -c python --version
```

### Available Commands in Dev Shell

Once in the dev shell, you can use these commands:

```bash
# Testing
run-tests     # Run tests with pytest
typecheck     # Type checking with mypy

# Code Quality
lint          # Lint code with ruff
format        # Format code with ruff
fmt           # Format all files using treefmt

# Build
build         # Build package with poetry
```

### Formatting

Format all files in the repository:

```bash
nix fmt
```

### NixOS Integration

#### Using as an Overlay

Add to your NixOS configuration:

```nix
{
  nixpkgs.overlays = [
    (import /path/to/ib_async).overlays.default
  ];
}
```

#### Using the NixOS Module

```nix
{
  imports = [
    (import /path/to/ib_async).nixosModules.default
  ];

  services.ib-async = {
    enable = true;
    installSystemWide = true;
  };
}
```

#### Using in a Flake

Add as an input to your flake:

```nix
{
  inputs.ib-async.url = "github:ib-api-reloaded/ib_async";

  outputs = { self, nixpkgs, ib-async }: {
    # Use the package
    packages.x86_64-linux.default = ib-async.packages.x86_64-linux.default;

    # Or use the overlay
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        {
          nixpkgs.overlays = [ ib-async.overlays.default ];
        }
      ];
    };
  };
}
```

## Dependencies

The flake uses:

- **flake-parts**: Modular flake structure
- **poetry2nix**: Convert Poetry projects to Nix
- **devshell**: Nice development shell with commands
- **treefmt-nix**: Unified code formatting
- **flake-root**: Project root detection

## Notes

- The docs group dependencies are excluded from the dev shell due to poetry2nix wheel compatibility issues
- `types-typed-ast` override is included as it was removed from nixpkgs
- Python 3.13 is used for the development environment
