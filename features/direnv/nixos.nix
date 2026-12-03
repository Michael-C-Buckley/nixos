{ config, lib, ... }:
{
  config = lib.mkIf config.programs.direnv.enable {
    programs.direnv = {
      silent = true;
      nix-direnv.enable = true;
    };
  };
}
