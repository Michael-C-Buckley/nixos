{
  # At time of writing, there is a severe concern about non-PQ algorithms
  # At least one top company has ordered all SSH keys removed as auth for public github
  # As such, I'm taking precautions
  services.openssh = {
    hostKeys = [
      {
        # Firstly, exclude all non-PQ key types
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
    ];
    settings = {
      # Remove traditional crypto from exchange and authorization
      KexAlgorithms = [ "mlkem768x25519-sha256" ];
      HostKeyAlgorithms = "ssh-mldsa44-ed25519";
      PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519";
      Ciphers = [
        "aes256-gcm@openssh.com"
        "chacha20-poly1305@openssh.com"
      ];
    };
  };
}
