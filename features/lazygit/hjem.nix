{
  pkgs,
  ...
}:
{
  packages = with pkgs; [
    delta
    difftastic
    lazygit
  ];

  xdg.config.files."lazygit/config.yml".source = ./config/config.yml;
}
