{ config, pkgs, ... }:
{
  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    envExtra = "source ${./config/zshenv}";
    profileExtra = "source ${./config/zprofile}";
    # The shared zshrc runs compinit after loading the plugins.
    enableCompletion = false;
    initContent = ''
      : ''${ZSH_PLUGIN_DIR=${pkgs.localZsh.plugins}}
      : ''${SHELL_COMMON_DIR=${pkgs.localZsh.shellConfig}}
      source ${./config/zshrc}
    '';
  };

  xdg.configFile."starship.toml".source = pkgs.localZsh.starshipConfig;
}
