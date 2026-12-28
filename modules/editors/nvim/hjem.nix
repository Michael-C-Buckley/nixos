{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  python = pkgs.python3.withPackages (ps: [
    ps.debugpy
    ps.pytest
  ]);
in
{
  options.custom.nvim.enable = lib.mkEnableOption "Neovim with its language tooling";

  config = lib.mkIf config.custom.nvim.enable {
    packages = [
      inputs.nib.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs.localNvim
      python
    ]
    ++ (with pkgs; [
      lua-language-server
      nixfmt
      ruff
      zuban
      gopls
      bash-language-server
      yaml-language-server
      vscode-langservers-extracted
      harper
      nushell
      fd
      ripgrep
      git
      lazygit
      uv
    ]);
  };
}
