{ config, pkgs, ... }:
let
  inherit (config.environment) loadEnv;
in
{
  packages = [
    pkgs.bashInteractive
    pkgs.git
  ];

  files.".bash_profile".text = ''
    [[ ! -r ~/.profile ]] || source ~/.profile
    source ~/.bashrc
  '';
  files.".bashrc".text = ''
    [[ $- == *i* ]] || return 0
    if [[ "''${_NIXOS_HJEM_ENV:-}" != ${loadEnv} ]]; then
      source ${loadEnv}
      export _NIXOS_HJEM_ENV=${loadEnv}
    fi
    ${pkgs.localBash.init}
  '';
}
