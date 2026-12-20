#!/bin/bash
# Run on a trusted Mac. No arguments means a read-only tool check.
set -euo pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
cd -P "$(dirname "$0")/.."

fail() { printf 'M575 Toggle: %s\n' "$*" >&2; exit 1; }
usage() {
    printf '%s\n' \
      './scripts/release.sh [--check]       Check tools only (default)' \
      './scripts/release.sh --sign          Build and use a Developer ID Application identity + Apple timestamp' \
      './scripts/release.sh --notarize      Submit the signed app to Apple and package it after acceptance' \
      './scripts/release.sh --finish UUID   Recheck a previous Apple submission without uploading again'
}
mode=--check
if [[ $# -gt 0 ]]; then mode=$1; fi
case "$mode" in
    --check|--help|--sign|--notarize) [[ $# -le 1 ]] || fail 'Unexpected extra arguments' ;;
    --finish) [[ $# == 2 ]] || fail '--finish needs the Apple submission UUID' ;;
    *) usage >&2; exit 2 ;;
esac
if [[ "$mode" == --help ]]; then usage; exit 0; fi
[[ $(uname -s) == Darwin ]] || fail 'Use macOS'
for tool in codesign plutil ditto shasum; do
    command -v "$tool" >/dev/null || fail "Missing $tool"
done
for tool in clang swiftc lipo notarytool stapler; do
    xcrun --find "$tool" >/dev/null || fail "Missing $tool in the selected developer tools"
done
xcrun --sdk macosx --show-sdk-path >/dev/null
[[ -x /usr/bin/syspolicy_check || -x /usr/sbin/spctl ]] || fail 'Gatekeeper assessment unavailable'
plutil -lint Info.plist
version=$(plutil -extract CFBundleShortVersionString raw -o - Info.plist)
[[ "$version" =~ ^[0-9]+(\.[0-9]+){1,2}$ ]] || fail 'Invalid marketing version'
if [[ "$mode" == --check ]]; then
    printf 'Tools available for %s. No credentials checked. No build or submission.\n' "$version"
    exit 0
fi

# Manual release only. Never infer an identity from the active keychain.
[[ -z "${CI:-}" && -z "${GITHUB_ACTIONS:-}" ]] || fail 'Run release steps outside CI'
identity=${DEVELOPER_ID_APPLICATION:-}
namePattern='^Developer ID Application: .+ \([A-Z0-9]{10}\)$'
requirement='anchor apple generic and certificate 1[field.1.2.840.113635.100.6.2.6] exists and certificate leaf[field.1.2.840.113635.100.6.1.13] exists'
if [[ "$identity" =~ ^[[:xdigit:]]{40}$ ]]; then
    requirement+=" and certificate leaf = H\"$identity\""
    matchName=0
elif [[ "$identity" =~ $namePattern && "$identity" != *$'\n'* && "$identity" != *$'\r'* ]]; then
    matchName=1
else
    fail 'Set DEVELOPER_ID_APPLICATION to the full Developer ID Application name or 40-digit SHA-1 fingerprint'
fi
candidate="$PWD/build/DeveloperID-$version"
app="$candidate/M575 Toggle.app"
archive="M575-Toggle-$version-macOS-universal.zip"
[[ ! -L build && ! -L "$candidate" && ! -L dist ]] || fail 'Refusing symlinked release directories'
check_bundle() {
    local bundle=$1 binary="$1/Contents/MacOS/M575Toggle"
    [[ -d "$bundle" && ! -L "$bundle" && -x "$binary" ]] || fail 'Missing universal app'
    local link
    link=$(find "$bundle" -type l -print -quit)
    [[ -z "$link" ]] || fail 'Unexpected symlink in app'
    cmp -s Info.plist "$bundle/Contents/Info.plist" || fail 'App metadata differs from source'
    [[ -s "$bundle/Contents/Resources/M575.icns" && -s "$bundle/Contents/Resources/M575 Toggle.dpi575" ]] ||
        fail 'Missing icon or toggle action'
    case "$(lipo -archs "$binary")" in
        'arm64 x86_64'|'x86_64 arm64') ;;
        *) fail 'Both arm64 and x86_64 are required' ;;
    esac
    codesign --verify --strict --all-architectures --deep "$bundle"
}
verify_identity() {
    local bundle=$1 arch details rights
    check_bundle "$bundle"
    codesign --verify --strict --all-architectures -R="$requirement" "$bundle"
    for arch in arm64 x86_64; do
        details=$(codesign --display --architecture "$arch" --verbose=4 "$bundle" 2>&1)
        grep -Eq '^CodeDirectory .*flags=.*[(,]runtime[,)]' <<< "$details" || fail 'Hardened Runtime missing'
        grep -Eq '^Timestamp=.+' <<< "$details" || fail 'Secure timestamp missing'
        grep -Eq '^Authority=Developer ID Application: ' <<< "$details" || fail 'Not a Developer ID Application signature'
        if [[ "$matchName" == 1 ]]; then
            grep -Fxq "Authority=$identity" <<< "$details" || fail 'Unexpected signing identity'
        fi
        rights=$(codesign --display --architecture "$arch" --entitlements - "$bundle" 2>/dev/null)
        [[ "$rights" != *com.apple.security.get-task-allow* ]] || fail 'Debug entitlement found'
    done
}

if [[ "$mode" == --sign ]]; then
    [[ -x ./build.sh && -x ./test.sh ]] || fail 'Missing executable build or test script'
    [[ ! -e "$candidate" ]] || fail "Candidate already exists: $candidate"
    ./test.sh
    mkdir -p build
    work=$(mktemp -d "$PWD/build/.sign.XXXXXXXX")
    trap 'rm -rf -- "$work"' EXIT
    # Keep private release records separate from the public app's file permissions.
    (umask 022; ARCHS='arm64 x86_64' OUTPUT_DIR="$work" ./build.sh)
    staged="$work/M575 Toggle.app"
    check_bundle "$staged"
    (umask 022; codesign --force --options runtime --timestamp --sign "$identity" "$staged")
    verify_identity "$staged"
    mkdir "$candidate"
    mv "$staged" "$app"
    printf 'Developer ID candidate (not notarized): %s\n' "$app"
    exit 0
fi

# Only --notarize may upload. --finish checks a submission already uploaded.
profile=${NOTARY_PROFILE:-}
[[ -n "$profile" && "$profile" != -* ]] || fail 'Set NOTARY_PROFILE to an existing notarytool keychain profile'
[[ ! -e "dist/$archive" && ! -e "dist/$archive.sha256" ]] || fail 'Release output already exists'
verify_identity "$app"
work=$(mktemp -d "$candidate/.package.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
if [[ "$mode" == --notarize ]]; then
    # Keep the receipt for recovery. A second upload for the same candidate is never automatic.
    receipt="$candidate/notary-submission.json"
    [[ ! -e "$receipt" && ! -L "$receipt" ]] || fail 'Receipt exists. Check the prior submission and use --finish UUID'
    ditto -c -k --keepParent "$app" "$work/submission.zip"
    (set -C; xcrun notarytool submit "$work/submission.zip" --keychain-profile "$profile" \
      --wait --output-format json > "$receipt") || fail "Check the Apple response in $receipt before retrying"
    job=$(plutil -extract id raw -o - "$receipt")
    state=$(plutil -extract status raw -o - "$receipt")
    printf 'Apple submission %s (%s)\n' "$job" "$state"
    [[ "$state" == Accepted ]] || fail 'Submission not accepted. Inspect the notary log'
else
    job=$2
fi
[[ "$job" =~ ^[[:xdigit:]]{8}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{4}-[[:xdigit:]]{12}$ ]] ||
    fail 'Invalid submission UUID'
xcrun notarytool info "$job" --keychain-profile "$profile" --output-format json > "$work/status.json"
[[ $(plutil -extract status raw -o - "$work/status.json") == Accepted ]] || fail 'Apple has not accepted this submission'
xcrun notarytool log "$job" --keychain-profile "$profile" "$work/log.json"
[[ ! -L "$candidate/notary-log-$job.json" ]] || fail 'Refusing symlinked notary log'
mv "$work/log.json" "$candidate/notary-log-$job.json"
printf 'Review the notary log before sharing: %s/notary-log-%s.json\n' "$candidate" "$job"

# Attach the ticket to the app, then verify the product from the new ZIP.
(umask 022; ditto "$app" "$work/M575 Toggle.app")
xcrun stapler staple "$work/M575 Toggle.app"
xcrun stapler validate "$work/M575 Toggle.app"
ditto -c -k --keepParent "$work/M575 Toggle.app" "$work/$archive"
ditto -x -k "$work/$archive" "$work/expanded"
final="$work/expanded/M575 Toggle.app"
verify_identity "$final"
xcrun stapler validate "$final"
if [[ -x /usr/bin/syspolicy_check ]]; then
    syspolicy_check distribution "$final"
else
    spctl --assess --type execute --verbose=2 "$final"
fi
(cd "$work" && shasum -a 256 "$archive" > "$archive.sha256" && shasum -a 256 -c "$archive.sha256")
mkdir -p dist
mv "$work/$archive.sha256" "$work/$archive" dist/
printf 'Verified local files: dist/%s and dist/%s.sha256\n' "$archive" "$archive"
