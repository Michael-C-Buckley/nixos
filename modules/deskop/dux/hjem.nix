{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  format = pkgs.formats.json { };
  overrides = config.programs.dux-shell.barOverrides;
  settings = builtins.fromJSON (builtins.readFile ./config/bar.json);
  overrideBar = bar: lib.recursiveUpdate bar (overrides.${bar.id} or { });
in
{
  _file = __curPos.file;
  key = __curPos.file;

  options.programs.dux-shell.barOverrides = lib.mkOption {
    type = lib.types.attrsOf (lib.types.attrsOf format.type);
    default = { };
    example = {
      default.screenPreferences = [ "eDP-1" ];
    };
    description = "Overrides by Dux bar ID. Lists such as widget layouts are replaced in full.";
  };

  config = lib.mkIf osConfig.programs.dux-shell.enable {
    xdg.config.files."dms/config.d/bar.json".source =
      if overrides == { } then
        ./config/bar.json
      else
        format.generate "dux-bar.json" (
          settings
          // {
            barConfigs = map overrideBar settings.barConfigs;
          }
        );
  };
}
