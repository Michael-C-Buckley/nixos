let
  nixosModule =
    { config, lib, ... }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      config = lib.mkMerge [
        { programs.direnv.enable = lib.mkDefault true; }
        (lib.mkIf config.programs.direnv.enable {
          programs.direnv = {
            silent = true;
            nix-direnv.enable = true;
          };
        })
      ];
    };
in
{
  tags = [ "base" ];

  inherit nixosModule;

  config.imports = [
    nixosModule
    ({ michaelHome, ... }: { hjem.users = michaelHome ./hjem.nix; })
  ];
}
