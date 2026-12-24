#!/bin/sh
set -eu
export PKG_CONFIG_PATH="/var/cache/hyprpm/$(id -un)/headersRoot/share/pkgconfig"
cd "$(dirname "$0")"
test "$(pkg-config --modversion hyprland)" = 0.57.2
# Never overwrite a shared object mapped by the compositor in place.
tmp=$(mktemp ./game-pointer.so.XXXXXX)
trap 'rm -f "$tmp"' EXIT
g++ -std=c++23 -fPIC -shared -fno-gnu-unique -O2 $(pkg-config --cflags hyprland lua) game-pointer.cpp -o "$tmp"
chmod 755 "$tmp"
mv -f "$tmp" game-pointer.so
