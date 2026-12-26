{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    # The shared zshrc already installs the hook.
    enableZshIntegration = false;
    config = builtins.fromTOML (builtins.readFile ./config/direnv.toml);
    stdlib = builtins.readFile ./config/direnvrc;
  };
}
