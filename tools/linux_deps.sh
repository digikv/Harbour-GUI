#!/bin/sh
# Linux without root: what the SDL3 build needs (cmake, the X11 extension
# headers) unpacked into ~/hg-deps instead of installed. With root, install
# cmake libxext-dev libxrandr-dev libxcursor-dev libxi-dev libxfixes-dev
# libxss-dev libxrender-dev libxtst-dev libgl-dev libegl-dev instead and skip this.
set -e
D="$HOME/hg-deps"
mkdir -p "$D/debs" "$D/root"
cd "$D/debs"
apt-get download libxext-dev libxrandr-dev libxcursor-dev libxi-dev libxfixes-dev \
                 libxss-dev libxrender-dev libxtst-dev \
                 libgl-dev libglx-dev mesa-common-dev libegl-dev libopengl-dev libgles-dev
for f in *.deb; do
   dpkg-deb -x "$f" "$D/root"
done
cd "$D"
if [ ! -d cmake ]; then
   curl -sL https://github.com/Kitware/CMake/releases/download/v3.31.6/cmake-3.31.6-linux-x86_64.tar.gz | tar xz
   mv cmake-3.31.6-linux-x86_64 cmake
fi
"$D/cmake/bin/cmake" --version | head -1
ls "$D/root/usr/include/X11/extensions"
# the -dev symlinks point at the runtime libraries: next to them, so cmake
# finds libXext.so etc. (SDL reads their sonames and loads them at run time)
for f in "$D"/root/usr/lib/x86_64-linux-gnu/*.so; do
   t=$(readlink "$f")
   [ -e "$D/root/usr/lib/x86_64-linux-gnu/$t" ] || cp "/usr/lib/x86_64-linux-gnu/$t" "$D/root/usr/lib/x86_64-linux-gnu/" 2>/dev/null || true
done
