{
  inputs,
  pkgs,
  ...
}:
{
  packages = [ inputs.beer.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  xdg.config.files."beer/beer.toml".source = ./config/beer.toml;
}
