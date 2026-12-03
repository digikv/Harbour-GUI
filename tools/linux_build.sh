#!/bin/sh
# Linux: builds Harbour-CUI's library, libhbimgui and the given samples
#   sh tools/linux_build.sh window/window_01 showcase/showcase ...
# HB_BIN: the folder of hbmk2 (default: on PATH, else /opt/harbour-core/bin/linux/gcc)
set -e
cd "$(dirname "$0")/.."
command -v hbmk2 >/dev/null || PATH="${HB_BIN:-/opt/harbour-core/bin/linux/gcc}:$PATH"
export PATH
( cd ../Harbour-CUI && hbmk2 hbcui.hbp -q0 2>&1 | grep -iE "error|warning" || true )
[ -d src ] && hbmk2 hbimgui.hbp -q0 2>&1 | grep -iE "error|warning" || true
[ $# -gt 0 ] && { sh samples/build.sh "$@" || true; }
exit 0
