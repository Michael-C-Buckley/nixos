# Set the status LEDs to match the current day or night period.
{
  coreutils,
  lib,
  writeShellApplication,
}:
let
  leds = [
    "/sys/class/leds/tpacpi::power"
    "/sys/class/leds/platform::micmute"
    "/sys/class/leds/platform::mute"
  ];
in
{
  inherit leds;
  package = writeShellApplication {
    name = "night-led";
    runtimeInputs = [ coreutils ];
    text = ''
      leds=(${lib.escapeShellArgs leds})

      period() {
        local hour
        hour=$(date +%H)
        if ((10#$hour >= 20 || 10#$hour < 8)); then echo night; else echo day; fi
      }

      apply() {
        local led
        for led in "''${leds[@]}"; do
          if [[ "$1" == night ]]; then
            # Nighttime: turn LEDs off.
            if [[ -w "$led/brightness" ]]; then echo 0 > "$led/brightness"; fi
          elif [[ -w "$led/brightness" && -r "$led/max_brightness" ]]; then
            # Daytime: restore each LED to its maximum brightness.
            cat "$led/max_brightness" > "$led/brightness"
          fi
        done
      }

      case "''${1:-apply}" in
        apply) apply "$(period)" ;;
        *)
          echo "usage: night-led [apply]" >&2
          exit 2
          ;;
      esac
    '';
  };
}
