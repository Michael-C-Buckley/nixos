{ config, lib, ... }:
{
  config = lib.mkIf config.programs.noctalia.enable {
    programs.noctalia.recommendedServices.enable = true;
  };
}
