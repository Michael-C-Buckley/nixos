{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  options.custom.beer.enable = lib.mkEnableOption "the beer terminal";

  config = lib.mkIf config.custom.beer.enable {
    packages = [ inputs.beer.packages.${pkgs.stdenv.hostPlatform.system}.default ];
    xdg.config.files."beer/beer.toml".source = ./config/beer.toml;
  };
}
