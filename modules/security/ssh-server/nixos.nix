{
  tags = [ "base" ];

  config =
    { lib, ... }:
    {
      _file = __curPos.file;
      key = __curPos.file;
      services.openssh = {
        # To prevent standard keys from being generated and only generate these
        hostKeys = lib.mkForce [
          {
            path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
            type = "mldsa44-ed25519";
          }
          {
            path = "/etc/ssh/ssh_host_ecdsa_key";
            type = "ecdsa";
            bits = "521";
          }
        ];

        openFirewall = lib.mkDefault true;

        settings = {
          KexAlgorithms = [
            "mlkem768x25519-sha256"
            "mlkem768nistp256-sha256"
            "sntrup761x25519-sha512"
            "sntrup761x25519-sha512@openssh.com"
          ];
          HostKeyAlgorithms = "ssh-mldsa44-ed25519";
          # Accept only safe algos
          PubkeyAcceptedAlgorithms = lib.concatStringsSep "," [
            # "ssh-mldsa87-p384"
            "ssh-mldsa44-ed25519"
            "ecdsa-sha2-nistp384"
            "ecdsa-sha2-nistp521"
            # "sk-ecdsa-sha2-nistp384@openssh.com"
            "rsa-sha2-512"
            "rsa-sha2-256"
          ];
          # If you're gonna go RSA, go as big as a yubikey will support
          # Though know this is actually weaker than P-384
          # P-521 matches RSA-16384 on effective strength, so consider those instead
          RequiredRSASize = 4096;
          Ciphers = [
            "aes256-gcm@openssh.com"
            "chacha20-poly1305@openssh.com"
          ];
        };
      };

      systemd = {
        generators.systemd-ssh-generator = "/dev/null";
        sockets.sshd-unix-local.enable = lib.mkForce false;
        sockets.sshd-vsock.enable = lib.mkForce false;
      };
    };
}
