{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.presets.base.enable = lib.mkEnableOption "the base home preset";

  config = lib.mkIf config.custom.presets.base.enable {
    custom = {
      nix.enable = lib.mkDefault true;
      git.enable = lib.mkDefault true;
      direnv.enable = lib.mkDefault true;
      nvim.enable = lib.mkDefault true;
      nushell.enable = lib.mkDefault true;
    };
    packages = import ./_hjem-packages.nix pkgs;
  };
}
