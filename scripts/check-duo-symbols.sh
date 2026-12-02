#!/usr/bin/env bash
# Asks the installed SDK which iPhone Duo symbols exist and their minimum iOS version.
# Type-checks duo-symbols-probe.swift with a low deployment target, so the compiler
# reports "is only available in iOS X or newer" for each symbol. A symbol the SDK
# does not have shows up as "cannot find" or "has no member". Writes nothing.
#
# Usage: check-duo-symbols.sh
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
echo "SDK: iphonesimulator $(xcrun --sdk iphonesimulator --show-sdk-version)"
xcrun -sdk iphonesimulator swiftc -typecheck -swift-version 6 \
    -target arm64-apple-ios18.0-simulator "$here/duo-symbols-probe.swift" 2>&1 |
    grep -E 'error: ' |
    sed -E 's/.*error: //' |
    sort -u
