{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.lazygit.enable = lib.mkEnableOption "lazygit with its diff tools";

  config = lib.mkIf config.custom.lazygit.enable {
    packages = with pkgs; [
      delta
      difftastic
      lazygit
    ];

    xdg.config.files."lazygit/config.yml".source = ./config/config.yml;
  };
}
