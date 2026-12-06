{ lib, pkgs, ... }:
{
  services.openssh = {
    package = pkgs.localOpensshP384Sk;
    hostKeys = [
      {
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
    ];
    settings = {
      KexAlgorithms = [ "mlkem768x25519-sha256" ];
      HostKeyAlgorithms = "ssh-mldsa44-ed25519";
      PubkeyAcceptedAlgorithms = lib.concatStringsSep "," [
        "ssh-mldsa44-ed25519"
        "ecdsa-sha2-nistp384"
        "ecdsa-sha2-nistp521"
        "sk-ecdsa-sha2-nistp384@openssh.com"
        "rsa-sha2-512"
        "rsa-sha2-256"
      ];
      RequiredRSASize = 4096;
      Ciphers = [
        "aes256-gcm@openssh.com"
        "chacha20-poly1305@openssh.com"
      ];
    };
  };
}
