#!/bin/sh
# Linux: builds the given applications (apps/build.sh) and runs each on a
# hidden display (Tab, F9, Esc, quit); prints "name rc" per application
#   sh tools/linux_apps.sh cnc cedit cuibuilder cbro
cd "$(dirname "$0")/.."
sh tools/linux_build.sh
command -v hbmk2 >/dev/null || PATH="${HB_BIN:-/opt/harbour-core/bin/linux/gcc}:$PATH"
export PATH
sh apps/build.sh "$@"
for a in "$@"; do
   HG_SCRIPT="20:key=tab;24:key=f9;30:key=esc;32:key=esc;36:quit" sh tools/xvfb_run.sh "apps/$a/$a"
   printf '%s %s  ' "$a" "$?"
done
echo
