let
  nixosModule =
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
      inherit (lib)
        getExe
        mkDefault
        optionalString
        ;

      oxwc = inputs.oxwc.packages.${pkgs.stdenv.hostPlatform.system}.default;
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
        ${optionalString (!config.programs.xwayland.enable) "export OWL_NO_XWAYLAND=1"}

        # Logs land in the journal: journalctl --user -t oxwc
        ${config.systemd.package}/bin/systemd-cat --identifier=oxwc \
          ${getExe oxwc} -s ${getExe sessionInit} "$@"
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
      _file = __curPos.file;
      key = __curPos.file;
      imports = [
        (import ../wayland-shell/nixos.nix).nixosModule
      ];

      # Automatically enable the basic wayland piecewise shell preset
      custom.wayland-shell.enable = mkDefault true;

      hjem.users = lib.mkIf (config.custom.users.michael.enable or false) {
        michael.xdg.config.files = {
          "oxwc/config.lua".source = ./config/config.lua;
          "oxwc/oxwc.lua".source = ./config/oxwc.lua;
        };
      };

      environment.systemPackages = builtins.attrValues {
        # The actual oxwc session items
        inherit oxwc sessionWrapper sessionInit;
        # Region screenshot shortcut in oxwc.lua
        inherit (pkgs)
          grim
          slurp
          ;
      };

      services.displayManager.sessionPackages = [ sessionEntry ];

      systemd.user.targets.oxwc-session = {
        description = "oxwc compositor session";
        documentation = [ "man:systemd.special(7)" ];
        bindsTo = [ "graphical-session.target" ];
        wants = [ "graphical-session-pre.target" ];
        after = [ "graphical-session-pre.target" ];
      };

      xdg.portal = {
        enable = mkDefault true;
        extraPortals = with pkgs; [
          xdg-desktop-portal-gtk
          xdg-desktop-portal-luminous
        ];
        config.oxwc = {
          default = "gtk";
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "luminous" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "luminous" ];
          "org.freedesktop.impl.portal.Secret" = [ "oo7-portal" ];
        };
      };

      # These are my defaults
      programs.xwayland.enable = mkDefault true;
      hardware.graphics.enable = mkDefault true;
      security.polkit.enable = mkDefault true;
      services.oo7.enable = true;

    };
in
{
  # MASKED: still really new
  enabled = false;
  tags = [ "desktop" ];

  inherit nixosModule;

  config.imports = [ nixosModule ];
}
