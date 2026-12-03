{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.presets.metal.enable = lib.mkEnableOption "defaults for bare metal Finix hosts";

  config = lib.mkIf config.custom.presets.metal.enable {
    custom.presets.base.enable = lib.mkDefault true;

    environment.systemPackages = import ./_packages.nix pkgs;

    services.netbird.enable = true;
  };
}
