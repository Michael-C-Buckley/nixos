{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.direnv.enable = lib.mkEnableOption "direnv with nix-direnv";

  config = lib.mkIf config.custom.direnv.enable {
    packages = with pkgs; [
      direnv
      nix-direnv
    ];
    xdg.config.files = {
      "direnv/direnv.toml".source = ./config/direnv.toml;
      "direnv/direnvrc".source = ./config/direnvrc;
      "direnv/lib/hjem-nix-direnv.sh".source = "${pkgs.nix-direnv}/share/nix-direnv/direnvrc";
    };
  };
}
