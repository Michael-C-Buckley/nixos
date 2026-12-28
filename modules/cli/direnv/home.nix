{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    # The shared shell configs already install the hook.
    enableBashIntegration = false;
    enableZshIntegration = false;
    config = builtins.fromTOML (builtins.readFile ./config/direnv.toml);
    stdlib = builtins.readFile ./config/direnvrc;
  };
}
