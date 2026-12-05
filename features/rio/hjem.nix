{
  config,
  lib,
  pkgs,
  ...
}:
let
  baseCfg = builtins.fromTOML (builtins.readFile ./configs/config.toml);
  inherit (config.custom) rio;
in
{
  options.custom.rio = {
    enable = lib.mkEnableOption { };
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

  config = lib.mkIf config.custom.rio.enable {
    packages = [ rio.package ];

    xdg.config.files."rio/config.toml".source = pkgs.writers.writeTOML "rio-config" (
      baseCfg // rio.extraConfig
    );
  };
}
