#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"

# Build locally by default. Developer ID signing is a separate, explicit step.
output=${OUTPUT_DIR:-$PWD/build}
output=${output:a}
target="$output/M575 Toggle.app"
requested=${ARCHS:-$(uname -m)}
architectures=( ${=requested} )
case "${(j: :)architectures}" in
    arm64|x86_64|'arm64 x86_64'|'x86_64 arm64') ;;
    *) print -u2 'ARCHS must be arm64, x86_64 or both, separated by a space.'; exit 2 ;;
esac

plutil -lint Info.plist
deployment=$(plutil -extract LSMinimumSystemVersion raw -o - Info.plist)
identifier=$(plutil -extract CFBundleIdentifier raw -o - Info.plist)
if [[ -e "$target" || -L "$target" ]]; then
    [[ ! -L "$target" && -f "$target/Contents/Info.plist" ]] &&
        [[ "$(plutil -extract CFBundleIdentifier raw -o - "$target/Contents/Info.plist")" == "$identifier" ]] ||
        { print -u2 "Refusing to replace a different app: $target"; exit 1; }
fi

mkdir -p "$output"
temp=$(mktemp -d "$output/.M575-build.XXXXXXXX")
cleanup() {
    if [[ -d "$temp/previous.app" && ! -e "$target" ]]; then
        mv "$temp/previous.app" "$target" || return 1
    fi
    rm -rf -- "$temp"
}
trap cleanup EXIT
bundle="$temp/M575 Toggle.app"
resources="$bundle/Contents/Resources"
binary="$bundle/Contents/MacOS/M575Toggle"
mkdir -p "$bundle/Contents/MacOS" "$resources"
cp Info.plist "$bundle/Contents/"
cp Design/M575.icns "$resources/"
cp LICENSE "$resources/LICENSE.txt"
printf '%s\n' 'M575 Toggle - Copyright (C) 2026 AriAlex2033' \
    'GNU General Public License version 3 only (GPL-3.0-only). No warranty.' \
    'https://github.com/AriAlex2033/M575-Toggle' > "$resources/NOTICE.txt"
printf 'M575 Toggle\n' > "$resources/M575 Toggle.dpi575"

count=$(plutil -extract CFBundleLocalizations raw -o - Info.plist)
for (( i=0; i<count; i++ )); do
    language=$(plutil -extract "CFBundleLocalizations.$i" raw -o - Info.plist)
    strings="Localization/$language.lproj"
    plutil -lint "$strings/Localizable.strings"
    cp -R "$strings" "$resources/"
done

sdk=$(xcrun --sdk macosx --show-sdk-path)
sources=( ./*.swift )
slices=()
for cpu in "${architectures[@]}"; do
    triple="$cpu-apple-macosx$deployment"
    object="$temp/Toggle-$cpu.o"
    slice="$temp/M575Toggle-$cpu"
    xcrun clang -target "$triple" -isysroot "$sdk" -O2 -Wall -Werror -fobjc-arc \
        -c Toggle.m -o "$object"
    xcrun swiftc -parse-as-library -module-name M575Toggle -target "$triple" -sdk "$sdk" \
        -O -module-cache-path "$temp/Modules" -import-objc-header Toggle.h \
        -framework IOKit -lsqlite3 "${sources[@]}" "$object" -o "$slice"
    slices+=("$slice")
done
if (( ${#slices[@]} == 1 )); then
    mv "$slices[1]" "$binary"
else
    xcrun lipo -create "${slices[@]}" -output "$binary"
fi
actual=" $(xcrun lipo -archs "$binary") "
for cpu in "${architectures[@]}"; do
    [[ "$actual" == *" $cpu "* ]] || { print -u2 "Missing architecture: $cpu"; exit 1; }
done
codesign --force --sign - --timestamp=none "$bundle"
codesign --verify --deep --strict --all-architectures "$bundle"

# Swap in only a verified bundle. The exit trap restores the prior one on failure.
if [[ -d "$target" ]]; then mv "$target" "$temp/previous.app"; fi
mv "$bundle" "$target"
print -r -- "Built $target (${(j:, :)architectures})"
