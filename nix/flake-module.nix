{ self, inputs, ... }:

{
  imports = [
    inputs.devshell.flakeModule
    ./treefmt.nix
  ];

  perSystem = { config, self', system, ... }:
    let
      pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [ inputs.poetry2nix.overlays.default ];
      };

      inherit (inputs.poetry2nix.lib.mkPoetry2Nix { inherit pkgs; })
        mkPoetryApplication
        mkPoetryEnv
        overrides;

      # Common source and dependencies
      src = self;

      # Poetry environment with all dependencies
      # Note: docs group excluded due to poetry2nix wheel compatibility issues
      # Don't specify groups to get main + dev dependencies
      poetryEnv = mkPoetryEnv {
        projectDir = src;
        preferWheels = true;
        # Explicitly include main and dev groups
        # (main group has aeventkit and nest-asyncio)
        groups = [ "main" "dev" ];

        overrides = overrides.withDefaults (final: prev: {
          # types-typed-ast was removed from nixpkgs
          # It's no longer needed for Python 3.8+ so we can safely null it
          types-typed-ast = null;
        });
      };

    in
    {
      # Package definition - Python library using poetry2nix
      packages = {
        ib-async = mkPoetryApplication {
          projectDir = src;
          preferWheels = true;

          # This is a library, not an application with scripts
          # But poetry2nix's buildPythonPackage doesn't handle poetry.lock well
          # so we use mkPoetryApplication but it works fine for libraries too

          overrides = overrides.withDefaults (final: prev: {
            # types-typed-ast was removed from nixpkgs
            # It's no longer needed for Python 3.8+ so we can safely null it
            types-typed-ast = null;
          });

          meta = with pkgs.lib; {
            description = "Python sync/async framework for Interactive Brokers API";
            homepage = "https://github.com/ib-api-reloaded/ib_async";
            license = licenses.bsd2;
            maintainers = [ ];
            platforms = platforms.unix;
          };
        };

        default = self'.packages.ib-async;
      };

      # Development shell configuration via devshell
      devshells = {
        default = {
          name = "ib_async";

          motd = ''
            {202}╔════════════════════════════════════════════════╗{reset}
            {202}║{reset}     {bold}ib_async Development Environment{reset}          {202}║{reset}
            {202}╚════════════════════════════════════════════════╝{reset}

            {14}Python sync/async framework for Interactive Brokers API{reset}

            $(type -p menu &>/dev/null && menu)
          '';

          packages = [
            poetryEnv
            pkgs.poetry
            pkgs.git
          ];

          commands = [
            {
              category = "development";
              package = pkgs.poetry;
            }
            {
              category = "development";
              package = pkgs.git;
            }
            {
              category = "testing";
              name = "run-tests";
              command = "pytest $@";
              help = "Run tests with pytest";
            }
            {
              category = "testing";
              name = "typecheck";
              command = "poetry run mypy ib_async $@";
              help = "Type checking with mypy";
            }
            {
              category = "code quality";
              name = "lint";
              command = "poetry run ruff check $@";
              help = "Lint code with ruff";
            }
            {
              category = "code quality";
              name = "format";
              command = "poetry run ruff format $@";
              help = "Format code with ruff";
            }
            {
              category = "code quality";
              name = "fmt";
              command = "${config.treefmt.build.wrapper}/bin/treefmt $@";
              help = "Format all files using treefmt";
            }
            {
              category = "build";
              name = "build";
              command = "poetry build";
              help = "Build package with poetry";
            }
          ];

          devshell.startup.install-editable = {
            text = ''
              # Install package metadata in editable mode
              # (only-root installs just the package, deps already in Nix env)
              poetry install --only-root --no-interaction --quiet 2>/dev/null || true
            '';
          };

          devshell.startup.info = {
            text = ''
              echo "Python: $(python --version)"
              echo "Poetry: $(poetry --version)"
            '';
          };

          env = [
            {
              name = "PYTHONPATH";
              eval = "$PRJ_ROOT";
            }
            {
              name = "POETRY_VIRTUALENVS_CREATE";
              value = "false";
            }
            {
              name = "POETRY_VIRTUALENVS_IN_PROJECT";
              value = "false";
            }
          ];
        };
      };

      # Formatter is provided by treefmt.nix
    };

  flake = {
    # Overlay for adding to other flakes
    overlays.default = final: prev: {
      ib-async = final.callPackage (
        { lib, poetry2nix }:
        let
          inherit (poetry2nix.lib.mkPoetry2Nix { pkgs = final; }) mkPoetryApplication overrides;
        in
        mkPoetryApplication {
          projectDir = self;
          preferWheels = true;

          overrides = overrides.withDefaults (pfinal: pprev: {
            types-typed-ast = null;
          });

          meta = with lib; {
            description = "Python sync/async framework for Interactive Brokers API";
            homepage = "https://github.com/ib-api-reloaded/ib_async";
            license = licenses.bsd2;
            maintainers = [ ];
            platforms = platforms.unix;
          };
        }
      ) { poetry2nix = inputs.poetry2nix; };
    };

    # NixOS module
    nixosModules.default = import ./module.nix;
  };
}
