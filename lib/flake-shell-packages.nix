# Tooling for working on this flake. The dev shell and the lefthook
# pre-commit jobs both rely on it, so the agent sandbox shares it too.
pkgs: with pkgs; [
  deadnix
  lefthook
  mdformat
  nil
  nixfmt
  selene
  shellcheck-minimal
  statix
  stylua
  taplo
  treefmt
  typos
  yamllint
]
