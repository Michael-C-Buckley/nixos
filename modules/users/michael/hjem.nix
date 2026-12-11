{ config, lib, ... }:
{
  user = "michael";
  directory = "/home/michael";
  custom.git.deployKeys.enable = true;
  environment.sessionVariables.NH_FLAKE = lib.mkDefault "\${NH_FLAKE:-${config.directory}/.config/flake}";
}
