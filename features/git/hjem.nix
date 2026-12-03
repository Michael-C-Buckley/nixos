{ pkgs, ... }:
let
  helper = pkgs.localGitCredentialSops;
in
{
  imports = [ ../hjem/hjem.nix ];

  packages = [ helper ];
  files.".local/bin/git-credential-sops".source = "${helper}/bin/git-credential-sops";
  xdg.config.files = {
    "git/config".source = ./config/config;
    "git/ignore".source = ./config/ignore;
  };
}
