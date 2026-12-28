{
  inputs,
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
}
