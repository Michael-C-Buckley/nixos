{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.presets.dev.enable = lib.mkEnableOption "development tools in the home";

  config = lib.mkIf config.custom.presets.dev.enable {
    packages = import ./_packages.nix pkgs;
  };
}
