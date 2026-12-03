{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.presets.base.packages.enable =
    lib.mkEnableOption "the base preset's command-line tools system-wide";

  config = lib.mkIf config.custom.presets.base.packages.enable {
    environment.systemPackages = import ./_packages.nix pkgs;
  };
}
