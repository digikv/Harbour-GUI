#!/bin/sh
# Linux: builds the given samples and runs each on a hidden display
# (Tab, Down, quit); prints "name rc" per sample
#   sh tools/linux_smoke.sh showcase/showcase controls/controls
cd "$(dirname "$0")/.."
sh tools/linux_build.sh "$@"
for p in "$@"; do
   HG_SCRIPT="12:key=tab;14:key=down;18:quit" sh tools/xvfb_run.sh "samples/$p"
   printf '%s %s  ' "${p##*/}" "$?"
done
echo
