#!/bin/sh
# builds Harbour-CUI samples, unchanged, as GUI programs:
#   sh build.sh controls dialog window/window_01 ...
cd "$(dirname "$0")"
for s in "$@"; do
   d=${s%%/*}; f=${s##*/}
   mkdir -p "$d"
   printf -- "-w3 -es2\n../../hbimgui.hbc\n" > "$d/hbmk.hbm"
   ( cd "$d" && hbmk2 "../../../Harbour-CUI/samples/$d/$f.prg" hbmk.hbm "-o$f" 2>&1 | grep -i "error\|warning\|undefined" )
done
