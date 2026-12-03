{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.presets.dev.enable = lib.mkEnableOption "development tools system-wide";

  config = lib.mkIf config.custom.presets.dev.enable {
    environment.systemPackages = import ./_packages.nix pkgs;
  };
}
