{ lib, pkgs, ... }:
{
  services.openssh = {
    # The patched OpenSSH version brings p384-sk and mldsa87-p384 keys
    package = pkgs.localOpensshP384Sk;
    # To prevent standard keys from being generated and only generate these
    hostKeys = lib.mkForce [
      # The nixos-unstable snapshot I use has this by default
      {
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
      # This was patched in
      {
        path = "/etc/ssh/ssh_host_mldsa87_p384_key";
        type = "mldsa87-p384";
      }
    ];
    settings = {
      KexAlgorithms = [
        "mlkem768x25519-sha256"
        "mlkem768nistp256-sha256"
        "sntrup761x25519-sha512"
        "sntrup761x25519-sha512@openssh.com"
      ];
      HostKeyAlgorithms = "ssh-mldsa44-ed25519";
      PubkeyAcceptedAlgorithms = lib.concatStringsSep "," [
        "ssh-mldsa87-p384" # Again, patched version key
        "ssh-mldsa44-ed25519"
        "ecdsa-sha2-nistp384"
        "ecdsa-sha2-nistp521"
        "sk-ecdsa-sha2-nistp384@openssh.com"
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
}
