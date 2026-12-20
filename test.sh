#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"
temp=$(mktemp -d "${TMPDIR:-/tmp}/M575Tests.XXXXXXXX")
trap 'rm -rf -- "$temp"' EXIT
plutil -lint Info.plist Localization/*.lproj/Localizable.strings
for suite in ButtonsTests LogicTests; do
    xcrun swiftc -parse-as-library -module-cache-path "$temp/modules" -lsqlite3 \
        Buttons.swift Logic.swift "Tests/$suite.swift" -o "$temp/$suite"
    "$temp/$suite"
done
