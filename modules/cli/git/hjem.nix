{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.git;
  helper = pkgs.localGitCredentialSops;
in
{
  options.programs.git.deployKeys.enable =
    lib.mkEnableOption "automatic deploy key selection for GitHub SSH fetches and pushes";

  config = {
    packages = [ helper ];
    files.".local/bin/git-credential-sops".source = "${helper}/bin/git-credential-sops";
    environment.sessionVariables.PATH = lib.mkIf cfg.deployKeys.enable "${pkgs.localGitSshDeploy}/bin:${config.environment.profileDirectory}/bin:\${PATH}";
    xdg.config.files = {
      "git/config".source = ./config/config;
      "git/common.inc".source = ./config/common.inc;
      "git/ignore".source = ./config/ignore;
    };
  };
}
