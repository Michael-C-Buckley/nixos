{ config, lib, ... }:
{
  _file = __curPos.file;
  key = __curPos.file;
  options.custom.oxwc.enable = lib.mkEnableOption "the oxwc Lua configuration";

  config = lib.mkIf config.custom.oxwc.enable {
    xdg.config.files = {
      "oxwc/config.lua".source = ./config/config.lua;
      "oxwc/oxwc.lua".source = ./config/oxwc.lua;
    };
  };
}
