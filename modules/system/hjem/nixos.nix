let
  nixosModule =
    {
      config,
      configPaths,
      hjemModules,
      inputs,
      lib,
      pinnedNix,
      pkgs,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      imports = [ inputs.hjem.nixosModules.default ];
      hjem = {
        specialArgs = {
          inherit
            inputs
            configPaths
            hjemModules
            pinnedNix
            ;
        };
        clobberByDefault = true;
        extraModules = [
          ./hjem.nix
        ];
      };
      systemd.services."hjem-reload@".serviceConfig.ExecStartPre = [
        "${pkgs.writeShellScript "hjem-after-link" ''
          set -eu
          case "$1" in
            ${lib.concatStringsSep "\n" (
              lib.mapAttrsToList (_: user: ''
                ${lib.escapeShellArg user.user}) exec ${user.activation.script} ;;
              '') (lib.filterAttrs (_: user: user.enable) config.hjem.users)
            )}
            *) exit 0 ;;
          esac
        ''} %i"
      ];
    };
in
{
  inherit nixosModule;

  config = {
    imports = [ nixosModule ];
    hjem.extraModules = [ ./hjem.nix ];
  };
}
