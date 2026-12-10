{

  boot.kernelParams = [
    "console=tty0"
    "console=ttyS0,115200n8"
  ];

  # Skip the pretty for these as it can mess with the serial consoles
  services.bootvine.enable = false;
}
