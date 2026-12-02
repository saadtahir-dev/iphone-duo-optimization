#!/usr/bin/env bash
# Prints the SDK and minimum OS stamped into a built app binary. Read-only.
# An SDK below 27.1 means no vertical bars and no full-screen layout on iPhone Duo.
#
# Usage: inspect-sdk-stamp.sh <Path/To/App.app>
set -euo pipefail

app="${1:?usage: inspect-sdk-stamp.sh <Path/To/App.app>}"
name="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$app/Info.plist")"
binary="$app/$name"

otool -l "$binary" | awk '
    /cmd LC_BUILD_VERSION/ { inside = 1; next }
    inside && /platform|minos|sdk/ { print "  " $1 " " $2 }
    inside && /sdk/ { inside = 0 }'

sdk="$(otool -l "$binary" | awk '/cmd LC_BUILD_VERSION/{f=1} f && $1=="sdk"{print $2; exit}')"
if [[ -n "$sdk" ]] && [[ "$(printf '%s\n27.1\n' "$sdk" | sort -V | head -1)" == "27.1" ]]; then
    echo "OK: built with SDK $sdk (27.1 or later)"
else
    echo "WARNING: built with SDK ${sdk:-unknown}; iPhone Duo full-screen layout and vertical bars need 27.1 or later"
fi
