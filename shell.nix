{ pkgs }:
let
  shellEnv = pkgs.buildEnv {
    name = "flake-shell-env";
    pathsToLink = [ "/bin" ];
    paths = import ./lib/flake-shell-packages.nix pkgs;
  };
in

pkgs.mkShellNoCC {
  packages = [ shellEnv ];
  shellHook = ''
    if [ -f .config/lefthook.toml ] && git rev-parse --show-toplevel >/dev/null 2>&1 &&
      ! lefthook check-install >/dev/null 2>&1; then
      lefthook install
    fi
  '';
}
