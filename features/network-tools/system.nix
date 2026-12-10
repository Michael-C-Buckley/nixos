args@{
  config,
  lib,
  pkgs,
  ...
}:
let
  roles = (import ./feature.nix).tags;
  hasRole = lib.any (tag: lib.elem tag roles) (args.tags or [ ]);
  # The named module exports also support preset selection without Lamina.
  hasPreset =
    (config.custom.presets.desktop.enable or false) || (config.custom.presets.server.enable or false);
in
{
  options.custom.network-tools.enable = lib.mkEnableOption "network diagnostic tools";

  config = {
    custom.network-tools.enable = lib.mkIf (hasRole || hasPreset) (lib.mkDefault true);

    environment.systemPackages = lib.mkIf config.custom.network-tools.enable (
      with pkgs;
      [
        # Web
        curl
        wget
        dig

        # Hardware
        ethtool
        tcpdump
        net-tools
        unixtools.arp
        unixtools.netstat
        iperf3

        # Layer 2
        bridge-utils
        cdpr
        lldpd
        vlan

        # Layer 3
        dhcpcd
        frr
        inetutils
        ndisc6

        # Security
        nmap
        wireguard-tools
      ]
    );
  };
}
