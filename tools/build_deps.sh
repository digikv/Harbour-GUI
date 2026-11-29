#!/bin/sh
# Fetches and builds what Harbour-GUI links: SDL3 (static) and cimgui (Dear ImGui).
# Windows: run in Git Bash with C:\msys64\mingw32\bin on PATH (gcc, cmake, mingw32-make,
# 32-bit, as the Harbour build). Linux: gcc, cmake, make, libgl-dev, X11/Wayland dev packages.
set -e
cd "$(dirname "$0")/.."
mkdir -p third_party && cd third_party

[ -d SDL ] || git clone --depth 1 --branch release-3.2.26 https://github.com/libsdl-org/SDL.git
[ -d cimgui ] || git clone --recursive https://github.com/cimgui/cimgui.git
(cd cimgui && git checkout 2a6a93f && git submodule update --init --recursive)

# Windows: build-sdl -> sdl3; Linux: build-sdl-linux -> sdl3-linux (one tree for both)
GEN="Unix Makefiles"; SUF="-linux"; EXTRA=""
case "$(uname -s)" in MINGW*|MSYS*) GEN="MinGW Makefiles"; SUF="";; esac
CMAKE=cmake
if [ -n "$SUF" ]; then
   # X11 only (no Wayland headers needed); without root the X11 extension
   # headers and cmake come from tools/linux_deps.sh (~/hg-deps)
   EXTRA="-DSDL_WAYLAND=OFF"
   if [ -d "$HOME/hg-deps/root" ]; then
      R="$HOME/hg-deps/root"
      EXTRA="$EXTRA -DCMAKE_C_FLAGS=-I$R/usr/include -DCMAKE_PREFIX_PATH=$R/usr -DCMAKE_LIBRARY_PATH=$R/usr/lib/x86_64-linux-gnu"
      export PKG_CONFIG_PATH="$R/usr/lib/x86_64-linux-gnu/pkgconfig"
   fi
   command -v cmake >/dev/null || CMAKE="$HOME/hg-deps/cmake/bin/cmake"
fi
$CMAKE -S SDL -B build-sdl$SUF -G "$GEN" -DCMAKE_BUILD_TYPE=Release \
      -DSDL_SHARED=OFF -DSDL_STATIC=ON -DSDL_TEST_LIBRARY=OFF $EXTRA \
      -DCMAKE_INSTALL_PREFIX="$(pwd)/sdl3$SUF"
$CMAKE --build build-sdl$SUF -j 8
$CMAKE --install build-sdl$SUF

cd ..
python3 -I tools/gen_ch.py third_party/cimgui/cimgui.h include/hbimgui.ch 2>/dev/null || \
python -I tools/gen_ch.py third_party/cimgui/cimgui.h include/hbimgui.ch
echo "done: now  hbmk2 hbimgui.hbp"
