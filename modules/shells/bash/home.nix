{ pkgs, ... }:
{
  programs.bash = {
    enable = true;
    # Let the shared bashrc initialize completion and history once.
    enableCompletion = false;
    historyFileSize = null;
    historySize = null;
    initExtra = pkgs.localBash.init;
  };
}
