{ config, lib, ... }:
{
  programs.git = {
    enable = true;
    # Leave identity, signing and credentials to the machine or private flake.
    includes = [
      { path = ./config/common.inc; }
      { path = "${config.xdg.configHome}/git/local.inc"; }
    ];
    ignores = builtins.filter (line: line != "") (
      lib.splitString "\n" (builtins.readFile ./config/ignore)
    );
  };
}
