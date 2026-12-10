{ config, lib, ... }:
{
  config = lib.mkMerge [
    { programs.direnv.enable = lib.mkDefault true; }
    (lib.mkIf config.programs.direnv.enable {
      programs.direnv = {
        silent = true;
        nix-direnv.enable = true;
      };
    })
  ];
}
