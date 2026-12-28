{
  config,
  lib,
  pkgs,
  ...
}:
let
  baseCfg = builtins.fromTOML (builtins.readFile ./configs/config.toml);
  inherit (config.programs) rio;
in
{
  options.programs.rio = {
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.rio;
      description = "Which package to use";
    };
    extraConfig = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      description = "Additional values to inject into the base config";
    };
  };

  config = {
    packages = [ rio.package ];

    xdg.config.files."rio/config.toml".source = pkgs.writers.writeTOML "rio-config" (
      baseCfg // rio.extraConfig
    );
  };
}
