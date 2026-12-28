let
  nixosModule =
    { config, lib, ... }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      config = lib.mkMerge [
        { programs.noctalia.enable = lib.mkDefault true; }
        (lib.mkIf config.programs.noctalia.enable {
          programs.noctalia.recommendedServices.enable = true;
        })
      ];
    };
in
{
  # MASKED: currently using dux
  enabled = false;
  tags = [ "desktop" ];

  inherit nixosModule;

  config = {
    imports = [ nixosModule ];
    hjem.extraModules = [ ./hjem.nix ];
  };
}
