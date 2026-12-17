{ lib, pkgs, ... }:
{
  boot = {
    initrd = {
      availableKernelModules = [
        "nvme"
        "xhci_pci"
        "uas"
        "sd_mod"
        "sdhci_pci"
      ];
      kernelModules = [
        "dm-snapshot"
        "dm_crypt"
        "dm_mod"
        "btrfs"
        # Keep the built-in and USB keyboards available for LUKS unlock.
        "i8042"
        "atkbd"
        "usbhid"
        "hid_generic"
      ];
    };
    supportedFilesystems.zfs = true;
    kernelParams = [ "amd_pstate=active" ];
    kernelModules = [
      "kvm"
      "kvm-amd"
      "virtiofs"
      "9p"
      "9pnet_virtio"
      "dm-snapshot"
      "dm_crypt"
      "dm_mod"
      "btrfs"
    ];
  };

  # I have a custom kernel that I tweak and exclude modules from
  # So it is prudent to have a dist kernel backup
  specialisation.nixpkgs-lts.configuration = {
    disabledModules = [ ./cachyos.nix ];
    boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
  };

  hardware.cpu.amd.updateMicrocode = true;
}
