{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.environment) loadEnv profileDirectory genericLinux;
  # Named so the store path reads ...-shell rather than ...-config
  shellCommon = builtins.path {
    name = "shell";
    path = ../shell/config;
  };
  zshenv = ''
    if [[ "''${_NIXOS_HJEM_ENV:-}" != ${loadEnv} ]]; then
      . ${loadEnv}
      export _NIXOS_HJEM_ENV=${loadEnv}
    fi
    source ${./config/zshenv}
  '';
in
{
  options.custom.zsh.enable = lib.mkEnableOption "Zsh with my config";

  config = lib.mkIf config.custom.zsh.enable {
    custom.starship.enable = lib.mkDefault true;

    packages = [ pkgs.zsh ];
    files.".zshenv".text = zshenv;
    xdg.config.files = {
      "zsh/.zshenv".text = zshenv;
      "zsh/.zshrc".text = ''
        : ''${ZSH_PLUGIN_DIR=${pkgs.localZsh.plugins}}
        : ''${SHELL_COMMON_DIR=${shellCommon}}
        fpath=(${profileDirectory}/share/zsh/site-functions $fpath)
      ''
      + lib.optionalString genericLinux ''
        # Nix's Zsh does not search the distribution's completion directories.
        fpath+=(/usr/share/zsh/site-functions(/-N) /usr/share/zsh/functions/**/*(/-N) /usr/share/zsh/vendor-completions(/-N) /usr/share/zsh/vendor-functions(/-N))
      ''
      + ''
        source ${./config/zshrc}
      '';
      "zsh/.zprofile".source = ./config/zprofile;
    };
  };
}
