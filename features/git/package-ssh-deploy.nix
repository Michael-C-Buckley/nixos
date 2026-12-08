{ pkgs }:
pkgs.writeShellApplication {
  name = "ssh";
  text = ''
    git_deploy_fallback_ssh=${pkgs.openssh}/bin/ssh
    git_deploy_ssh_add=${pkgs.openssh}/bin/ssh-add
    git_deploy_ssh_keygen=${pkgs.openssh}/bin/ssh-keygen
    ${builtins.readFile ./config/git-ssh-deploy.sh}
  '';
}
