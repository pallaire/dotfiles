#!/bin/bash
# Turns GNOME HDR on, runs the command it's given, then turns HDR back off.
#
# Use this command to launch the game in steam:
# DXVK_HDR=1 ~/.local/bin/hdr-game gamescope --backend wayland -W 3840 -H 2160 -f --hdr-enabled -- %command% --launcher-skip
#
# With FPS and frame limit at 60fps
# DXVK_HDR=1 ~/bin/hdrgaming.sh mangohud gamescope --backend wayland -W 3840 -H 2160 -r 60 --framerate-limit 60 -f --hdr-enabled -- %command% --launcher-skip
#
MON="DP-1"               # from gdctl show
MODE="3840x2160@120.000" # from gdctl show
SCALE="1.5"              # from gdctl show

setmode() {
  # Steam's LD_PRELOAD can break Python tools, so drop it for gdctl
  env -u LD_PRELOAD -u LD_LIBRARY_PATH \
    gdctl set --logical-monitor --primary --scale "$SCALE" \
    --monitor "$MON" --mode "$MODE" --color-mode "$1"
}

trap 'setmode default' EXIT # runs on normal exit, crash, or Ctrl+C
setmode bt2100
sleep 2 # give the monitor time to switch modes
"$@"
