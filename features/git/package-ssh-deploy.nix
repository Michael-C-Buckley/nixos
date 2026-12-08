{ pkgs }:
pkgs.writeShellApplication {
  name = "ssh";
  text = ''
    git_deploy_fallback_ssh=${pkgs.openssh}/bin/ssh
    ${builtins.readFile ./config/git-ssh-deploy.sh}
  '';
}
