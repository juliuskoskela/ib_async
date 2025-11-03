{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.services.ib-async;
in
{
  options.services.ib-async = {
    enable = mkEnableOption "ib_async Python library";

    package = mkOption {
      type = types.package;
      default = pkgs.ib-async;
      defaultText = literalExpression "pkgs.ib-async";
      description = "The ib_async package to use";
    };

    installSystemWide = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to install ib_async system-wide";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = mkIf cfg.installSystemWide [ cfg.package ];
  };
}
