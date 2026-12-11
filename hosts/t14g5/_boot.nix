{
  boot = {
    loader.efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };

    lanzaboote = {
      enable = true;
      # Use the existing Secure Boot keys on the @sbctl-keys subvolume.
      pkiBundle = "/var/lib/sbctl";
      settings = {
        timeout = 10;
        console-mode = "max";
        editor = false;
      };
    };
  };
}
