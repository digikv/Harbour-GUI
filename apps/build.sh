#!/bin/sh
# builds the Harbour-CUI applications, unchanged, as GUI programs:
#   sh apps/build.sh cedit cnc cuibuilder cbro
# A copy of each one's .hbp (../Harbour-CUI/samples/<app>) goes to apps/<app>:
# its files point back to the sources, its -o and hbtui.hbc go, hbimgui.hbc
# comes in (it names hbtui.hbc itself, the nul GT first). Nothing is written
# into Harbour-CUI (its own -o would put the GUI program over the CUI one).
cd "$(dirname "$0")"
# Harbour-CUI next to Harbour-GUI (Harbour-CUI-main: GitHub's zip)
C=Harbour-CUI; [ -d "../../$C" ] || C=Harbour-CUI-main
for a in "$@"; do
   mkdir -p "$a"
   S="../../../$C/samples/$a"
   [ -f "$a/$S/$a.hbp" ] || { echo "no $a.hbp"; continue; }
   # an optional {filter} at the start of a line; one path rule per line
   # (the CRs go first: the .hbp has CRLF, and $ must match before them on Linux too)
   tr -d '\r' < "$a/$S/$a.hbp" | sed -e '/^-o/d' -e '/hbtui\.hbc/d' \
       -e "s#hb_ispath='#hb_ispath='$S/#g" \
       -e "s#^\(\({[^}]*}\)\{0,1\}\)-i\([^ ]*\)\$#\1-i$S/\3#" -e t \
       -e "s#^\(\({[^}]*}\)\{0,1\}\)-L\([^ ]*\)\$#\1-L$S/\3#" -e t \
       -e "s#^\(\({[^}]*}\)\{0,1\}\)\([^-{ \#][^ ]*\.\(prg\|c\|rc\)\)\$#\1$S/\3#" \
       > "$a/$a.hbp"
   printf -- "-o%s\n../../hbimgui.hbc\n" "$a" >> "$a/$a.hbp"
   ( cd "$a" && hbmk2 -gtnul "$a.hbp" 2>&1 | grep -i "error\|warning\|undefined" )
done
true
