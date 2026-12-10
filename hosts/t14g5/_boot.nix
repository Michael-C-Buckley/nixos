{
  boot = {
    loader.efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };

    lanzaboote = {
      enable = true;
      # Use the existing Secure Boot keys on the shared @sbctl-keys subvolume.
      pkiBundle = "/var/lib/sbctl";
      # Keep a nixos-latest.conf entry above individual NixOS generations.
      latestEntry.enable = true;
      settings = {
        timeout = 10;
        console-mode = "max";
        editor = false;
        default = "@saved";
      };
    };
  };
}
