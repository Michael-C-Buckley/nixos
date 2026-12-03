{
  inputs,
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [ inputs.sops-nix.nixosModules.default ];

  options.custom.sops.enable = lib.mkEnableOption "sops-nix secrets with TPM-backed age keys";

  config = lib.mkIf config.custom.sops.enable {
    # Other security modules will provide addition components, like TPM
    environment.systemPackages = with pkgs; [
      sops
      age
    ];

    # I'm using TPMs almost all the time
    sops.age = lib.mkIf config.security.tpm2.enable {
      plugins = [ pkgs.age-plugin-tpm ];
      keyFile = "/var/lib/keys/tpm_host.key";
      sshKeyPaths = [ ];
    };
  };
}
