{ pkgs }:
pkgs.writeShellApplication {
  name = "ssh";
  runtimeInputs = [ pkgs.coreutils ];
  text = ''
    git_deploy_fallback_ssh=${pkgs.openssh}/bin/ssh
    git_deploy_ssh_add=${pkgs.openssh}/bin/ssh-add
    ${builtins.readFile ./config/git-ssh-deploy.sh}
  '';
}
