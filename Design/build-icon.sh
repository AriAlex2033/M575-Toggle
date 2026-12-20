#!/bin/zsh
set -eu
cd "${0:A:h}"
tmp=$(mktemp -d "$PWD/.icons.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
mkdir "$tmp/M575.iconset"
clang -O2 -Wall -Werror -fobjc-arc -framework Foundation -framework CoreGraphics -framework ImageIO Icon.m -o "$tmp/render"
"$tmp/render" "$tmp/M575.iconset"
iconutil -c icns "$tmp/M575.iconset" -o M575.icns
cp "$tmp/M575.iconset/icon_512x512@2x.png" M575.png
