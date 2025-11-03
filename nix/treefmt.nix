{ inputs, ... }:

{
  imports = [
    inputs.flake-root.flakeModule
    inputs.treefmt-nix.flakeModule
  ];

  perSystem = { config, pkgs, ... }: {
    treefmt = {
      inherit (config.flake-root) projectRootFile;

      programs = {
        # Nix
        nixfmt.enable = true;
        nixfmt.package = pkgs.nixfmt-rfc-style;

        deadnix.enable = true; # removes dead nix code
        statix.enable = true; # prevents use of nix anti-patterns

        # Python
        ruff.check = true;
        ruff.format = true;

        # Markdown and other text files
        prettier.enable = true;
      };

      settings = {
        global.excludes = [
          "*.lock"
          "*.pyc"
          "__pycache__"
          ".pytest_cache"
          ".mypy_cache"
          ".ruff_cache"
          "*.egg-info"
          "dist"
          "build"
          ".git*"
          "*.png"
          "*.svg"
          "*.jpg"
          "*.jpeg"
          "*.pdf"
          "LICENSE"
        ];
      };
    };

    formatter = config.treefmt.build.wrapper;
  };
}

