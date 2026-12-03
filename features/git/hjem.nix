{
  config,
  lib,
  pkgs,
  ...
}:
let
  helper = pkgs.localGitCredentialSops;
in
{
  options.custom.git.enable = lib.mkEnableOption "my Git config and sops credential helper";

  config = lib.mkIf config.custom.git.enable {
    packages = [ helper ];
    files.".local/bin/git-credential-sops".source = "${helper}/bin/git-credential-sops";
    xdg.config.files = {
      "git/config".source = ./config/config;
      "git/ignore".source = ./config/ignore;
    };
  };
}
