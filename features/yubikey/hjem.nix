{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.yubikey.enable = lib.mkEnableOption "YubiKey tools";

  config = lib.mkIf config.custom.yubikey.enable {
    packages = import ./_packages.nix pkgs;
  };
}
