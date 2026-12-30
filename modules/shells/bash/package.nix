{ configPaths, pkgs }:
let
  shellCommon = builtins.path {
    name = "shell";
    path = configPaths.shell;
  };
  tools = with pkgs; [
    git
    fd
    ripgrep
    zoxide
    eza
    bat
    fzf
    carapace
    direnv
  ];

  init = ''
    : "''${SHELL_COMMON_DIR:=${shellCommon}}"
    _bash_completion=${pkgs.bash-completion}/share/bash-completion/bash_completion
    _bash_ble=${pkgs.blesh}/share/blesh/ble.sh
    _bash_flyline=${pkgs.flyline}/lib/libflyline${pkgs.stdenv.hostPlatform.extensions.sharedLibrary}
    source ${./config}/bashrc
  '';
  rc = pkgs.writeText "bashrc" ''
    export PATH="${pkgs.lib.makeBinPath tools}:$PATH"
    ${init}
  '';
in
# Only wrap bash. In particular, don't put a custom sh on PATH.
pkgs.runCommand "bash"
  {
    nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
    meta.mainProgram = "bash";
    passthru = {
      inherit init;
      shellConfig = configPaths.shell;
    };
  }
  ''
    makeBinaryWrapper ${pkgs.bashInteractive}/bin/bash "$out/bin/bash" \
      --add-flags "--rcfile ${rc}"
  ''
