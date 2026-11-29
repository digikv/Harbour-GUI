#!/bin/sh
# Runs a program on a hidden X display (Xvfb: no window on the desktop, no
# keys or mouse taken from the user), e.g. with an HG_SCRIPT test script:
#   HG_SCRIPT="20:shot=a.bmp;22:quit" sh tools/xvfb_run.sh samples/showcase/showcase
# XVFB_SIZE: the screen (default 1920x1080x24)
P=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
shift
N=77
while [ -e /tmp/.X$N-lock ]; do N=$((N + 1)); done
Xvfb :$N -screen 0 "${XVFB_SIZE:-1920x1080x24}" +extension GLX -nolisten tcp >/dev/null 2>&1 &
X=$!
i=0
while [ ! -e /tmp/.X11-unix/X$N ] && [ $i -lt 50 ]; do sleep 0.1; i=$((i + 1)); done
cd "$(dirname "$P")"
DISPLAY=:$N timeout "${XVFB_TIMEOUT:-60}" "$P" "$@"
R=$?
kill $X 2>/dev/null
wait $X 2>/dev/null
exit $R
