{
  imports = [ ../hjem/hjem.nix ];

  xdg.config.files."starship.toml".source = ./config/default.toml;
}
