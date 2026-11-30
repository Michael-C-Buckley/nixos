#  CLANKED: this was produced by Opus 5.5 for rapid testing and so far has worked
# oxwc has no upstream NixOS module yet, so this fills the gap:
# a greetd/display-manager session, systemd + dbus environment import,
# a session target so graphical-session.target services start, and portals.
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.programs.oxwc;
  inherit (lib)
    getExe
    mkDefault
    mkEnableOption
    mkIf
    mkOption
    optionalString
    types
    ;

  systemctl = "${config.systemd.package}/bin/systemctl";

  # Variables shared with the systemd user manager and dbus activation
  sessionVars = lib.concatStringsSep " " [
    "WAYLAND_DISPLAY"
    "DISPLAY"
    "XDG_CURRENT_DESKTOP"
    "XDG_SESSION_DESKTOP"
    "XDG_SESSION_TYPE"
    "OXWC_SOCKET"
  ];

  # Runs inside the compositor (passed as `oxwc -s`) once the wayland socket exists
  sessionInit = pkgs.writeShellScriptBin "oxwc-session-init" ''
    ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd ${sessionVars}
    ${systemctl} --user start oxwc-session.target
  '';

  # What the session entry launches; tears the session target down on exit
  sessionWrapper = pkgs.writeShellScriptBin "oxwc-session" ''
    export XDG_CURRENT_DESKTOP=oxwc
    export XDG_SESSION_DESKTOP=oxwc
    export XDG_SESSION_TYPE=wayland
    ${optionalString (!cfg.xwayland.enable) "export OWL_NO_XWAYLAND=1"}

    # Logs land in the journal: journalctl --user -t oxwc
    ${config.systemd.package}/bin/systemd-cat --identifier=oxwc \
      ${getExe cfg.package} -s ${getExe sessionInit} "$@"
    rc=$?

    ${systemctl} --user stop oxwc-session.target
    ${systemctl} --user unset-environment ${sessionVars}
    exit $rc
  '';

  sessionEntry = pkgs.writeTextFile {
    name = "oxwc-wayland-session";
    destination = "/share/wayland-sessions/oxwc.desktop";
    text = ''
      [Desktop Entry]
      Name=oxwc
      Comment=A dynamic Wayland compositor configured in Lua
      Exec=${getExe sessionWrapper}
      Type=Application
      DesktopNames=oxwc
    '';
    derivationArgs.passthru.providedSessions = [ "oxwc" ];
  };
in
{
  options.programs.oxwc = {
    enable = mkEnableOption "oxwc, a dynamic Wayland compositor configured in Lua";

    package = mkOption {
      type = types.package;
      default = inputs.oxwc.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "inputs.oxwc.packages.\${system}.default";
      description = "The oxwc package (also provides oxwc-bar and oxwc-msg).";
    };

    xwayland.enable = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to provide Xwayland for X11 clients (sets OWL_NO_XWAYLAND when off).";
    };

    extraPackages = mkOption {
      type = types.listOf types.package;
      default = [ pkgs.foot ];
      defaultText = lib.literalExpression "[ pkgs.foot ]";
      description = ''
        Extra packages installed alongside oxwc. The generated default
        ~/.config/oxwc/config.lua uses foot as its terminal, so it is
        included to keep a first launch usable.

        Note: the session passes `-s oxwc-session-init` to import the
        environment into systemd, which overrides `oxwc.set_startup` in
        the Lua config; use `oxwc.autostart` there instead.
      '';
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [
      cfg.package
      sessionWrapper
      sessionInit
    ]
    ++ cfg.extraPackages;

    services.displayManager.sessionPackages = [ sessionEntry ];

    systemd.user.targets.oxwc-session = {
      description = "oxwc compositor session";
      documentation = [ "man:systemd.special(7)" ];
      bindsTo = [ "graphical-session.target" ];
      wants = [ "graphical-session-pre.target" ];
      after = [ "graphical-session-pre.target" ];
    };

    # oxwc implements wlr-screencopy, so the wlr portal handles screenshots/screencast
    xdg.portal = {
      enable = mkDefault true;
      extraPortals = [
        pkgs.xdg-desktop-portal-wlr
        pkgs.xdg-desktop-portal-gtk
      ];
      config.oxwc.default = [
        "wlr"
        "gtk"
      ];
    };

    programs.xwayland.enable = mkIf cfg.xwayland.enable (mkDefault true);
    hardware.graphics.enable = mkDefault true;
    security.polkit.enable = mkDefault true;
  };
}
