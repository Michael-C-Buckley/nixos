{
  configPaths,
  inputs,
  pkgs,
}:
let
  starshipConfig = configPaths.starship + "/default.toml";
  # Named so the store path reads ...-shell rather than ...-config
  shellCommon = builtins.path {
    name = "shell";
    path = configPaths.shell;
  };

  tools = with pkgs; [
    fd
    ripgrep
    starship
    zoxide
    eza
    bat
    fzf
  ];

  # zshrc's `plug owner/repo [file]` sources $ZSH_PLUGIN_DIR/<repo>/<file>, so
  # each entry is named after its upstream repository.
  mkPlugins =
    fzfTab:
    pkgs.linkFarm "zsh-plugins" {
      inherit (inputs) zsh-git-tab zsh-transient-prompt fast-abbr-highlighting;
      fzf-tab = fzfTab;
      zsh-abbr = "${pkgs.zsh-abbr}/share/zsh/zsh-abbr";
      zsh-autosuggestions = "${pkgs.zsh-autosuggestions}/share/zsh/plugins/zsh-autosuggestions";
      fast-syntax-highlighting = "${pkgs.zsh-fast-syntax-highlighting}/share/zsh/plugins/fast-syntax-highlighting";
    };

  config = pkgs.linkFarm "zsh-config" {
    ".zshenv" =
      pkgs.writeText "wrapped-zshenv"
        # bash
        ''
          _zsh_startup_dir=$ZDOTDIR
          source ${./config/zshenv}
          ZDOTDIR=$_zsh_startup_dir
          unset _zsh_startup_dir
          typeset +x ZDOTDIR ZSH_PLUGIN_DIR
          export PATH="${pkgs.lib.makeBinPath tools}:$PATH"
          # Let login shells read the system zprofile before opting out of the system zshrc.
          [[ -o login ]] || unsetopt GLOBAL_RCS
        '';

    ".zprofile" =
      pkgs.writeText "wrapped-zprofile"
        # bash
        ''
          unsetopt GLOBAL_RCS
          source ${./config/zprofile}
        '';

    ".zshrc" = ./config/zshrc;
  };
in
pkgs.symlinkJoin {
  name = "zsh";
  paths = [ pkgs.zsh ];
  nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
  postBuild = ''
    wrapProgram "$out/bin/zsh" \
      --set ZDOTDIR ${config} \
      --set STARSHIP_CONFIG ${starshipConfig} \
      --set-default SHELL_COMMON_DIR ${shellCommon} \
      --set-default ZSH_PLUGIN_DIR ${mkPlugins "${pkgs.zsh-fzf-tab}/share/fzf-tab"}
  '';
  meta.mainProgram = "zsh";
  passthru = {
    inherit starshipConfig;
    shellConfig = configPaths.shell;
    inherit (pkgs.zsh) shellPath;
    # Host Zsh versions can differ from the one used to compile the native fzf-tab module.
    plugins = mkPlugins pkgs.zsh-fzf-tab.src;
  };
}
