{ config, lib, ... }:
{
  config = lib.mkMerge [
    { programs.noctalia.enable = lib.mkDefault true; }
    (lib.mkIf config.programs.noctalia.enable {
      programs.noctalia.recommendedServices.enable = true;
    })
  ];
}
