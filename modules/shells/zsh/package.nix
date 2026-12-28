{
  configPaths,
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
    git
    fd
    ripgrep
    starship
    zoxide
    eza
    bat
    fzf
  ];

  config = pkgs.linkFarm "zsh-config" {
    ".zshenv" =
      pkgs.writeText "wrapped-zshenv"
        # bash
        ''
          _zsh_startup_dir=$ZDOTDIR
          source ${./config/zshenv}
          ZDOTDIR=$_zsh_startup_dir
          unset _zsh_startup_dir
          typeset +x ZDOTDIR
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

    ".zshrc" = "${./config}/zshrc";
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
      --set-default SHELL_COMMON_DIR ${shellCommon}
  '';
  meta.mainProgram = "zsh";
  passthru = {
    inherit starshipConfig;
    shellConfig = configPaths.shell;
    inherit (pkgs.zsh) shellPath;
  };
}
