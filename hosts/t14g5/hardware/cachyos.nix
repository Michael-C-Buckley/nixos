{
  inputs,
  lib,
  pkgs,
  t14KernelOverrides,
  ...
}:
let
  cachyosPackages = inputs.cachyos.packages.${pkgs.stdenv.hostPlatform.system};
  baseKernel = cachyosPackages.linux-cachyos-bore-lto-zen4;
  localVersion = "-cachyos-t14";
  kernel = baseKernel.override (
    {
      pname = "linux-cachyos-t14";
      modDirVersion = "${lib.versions.pad 3 baseKernel.version}${localVersion}";
      structuredExtraConfig = with lib.kernel; {
        LOCALVERSION = freeform localVersion;
        LOCALVERSION_AUTO = no;

        # Keep the BPF support and type information needed by sched_ext.
        BPF_SYSCALL = yes;
        BPF_JIT = yes;
        DEBUG_INFO_BTF = yes;
        SCHED_CLASS_EXT = yes;

        # Recorded drivers that the CachyOS defconfig did not enable.
        I3C = module;
        USB_ONBOARD_DEV = module;

        # Storage, LUKS, and keyboard/FIDO2 access in the initrd.
        BLK_DEV_NVME = module;
        BLK_DEV_DM = module;
        DM_CRYPT = module;
        DM_SNAPSHOT = module;
        BTRFS_FS = module;
        USB_XHCI_HCD = module;
        USB_XHCI_PCI = module;
        USB_UAS = module;
        USB_STORAGE = module;
        SCSI = yes;
        BLK_DEV_SD = module;
        MMC = module;
        MMC_BLOCK = module;
        MMC_SDHCI = module;
        MMC_SDHCI_PCI = module;
        SERIO_I8042 = yes;
        KEYBOARD_ATKBD = yes;
        USB_HID = module;
        HID_GENERIC = module;
        HIDRAW = yes;
      };
    }
    // t14KernelOverrides
  );
  kernelPackages = (pkgs.linuxPackagesFor kernel).extend (
    final: _: {
      # Use this kernel package scope for ZFS's kernel and build flags.
      zfs_cachyos = final.callPackage "${inputs.cachyos}/zfs-cachyos" {
        inherit (inputs.cachyos) inputs;
        variant = kernel.zfsVariant;
      };
    }
  );
in
{
  _module.args.t14KernelOverrides = lib.mkDefault { };

  boot = {
    kernelPackages = lib.mkForce kernelPackages;
    zfs.package = kernelPackages.zfs_cachyos;
    initrd = {
      # A pruned kernel only provides the drivers selected for this host.
      includeDefaultModules = t14KernelOverrides.autoModules or true;
      availableKernelModules = [ "mmc_block" ];
    };
  };
}
