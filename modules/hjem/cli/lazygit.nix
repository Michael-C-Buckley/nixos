{
  pkgs,
  configPaths,
  ...
}:
{
  packages = with pkgs; [
    delta
    difftastic
    lazygit
  ];

  xdg.config.files."lazygit/config.yml".source = configPaths.lazygit + "/config.yml";
}
