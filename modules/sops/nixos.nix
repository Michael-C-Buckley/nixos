{
  tags = [ "base" ];

  config =
    {
      inputs,
      config,
      pkgs,
      lib,
      ...
    }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      imports = [ inputs.sops-nix.nixosModules.default ];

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
