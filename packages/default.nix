{
  inputs,
  pkgs,
  configPaths,
  ...
}:
let
  git-credential-sops = pkgs.callPackage ./git/git-credential-sops.nix {
    inherit configPaths;
  };
  nvim = pkgs.callPackage ./nvim { inherit configPaths; };
  git = pkgs.callPackage ./git/git.nix { inherit configPaths git-credential-sops; };
in
{
  inherit nvim git git-credential-sops;
  comview = pkgs.callPackage ./comview { inherit inputs; };
  zsh = pkgs.callPackage ./zsh { inherit configPaths inputs; };
  fish = pkgs.callPackage ./fish { inherit configPaths; };
  nushell = pkgs.callPackage ./nushell { inherit configPaths; };
  helix = pkgs.callPackage ./helix { inherit inputs configPaths; };
  claudebox = pkgs.callPackage ./claudebox {
    inherit inputs;
    localGit = git;
  };
}
// pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
  gram = pkgs.callPackage ./gram { };
  # not actually rex, see package for more info
  rex = pkgs.callPackage ./rex { inherit inputs; };
}
// pkgs.lib.optionalAttrs (inputs ? "tack-${pkgs.stdenv.hostPlatform.system}") {
  tack = pkgs.callPackage ./tack { inherit inputs; };
}
