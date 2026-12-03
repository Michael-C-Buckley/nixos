# Tools for hosts that run on bare metal
pkgs: with pkgs; [
  # System
  killall
  expect
  efibootmgr
  gptfdisk
  parted

  # Performance
  btop

  # Hardware
  usbutils
  pciutils
]
