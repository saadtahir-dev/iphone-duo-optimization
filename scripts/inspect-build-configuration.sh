#!/usr/bin/env bash
# Prints the build facts the iPhone Duo workflow depends on. Read-only.
#
# Usage: inspect-build-configuration.sh -scheme <Scheme> [-project X.xcodeproj | -workspace X.xcworkspace]
# Any xcodebuild arguments are passed through to `xcodebuild -showBuildSettings`.
set -euo pipefail

echo "== Xcode"
xcodebuild -version
echo "iOS SDK installed: $(xcrun --sdk iphoneos --show-sdk-version)"

echo "== Build settings (first target in the scheme)"
xcodebuild -showBuildSettings "$@" 2>/dev/null |
    grep -E '^[[:space:]]+(TARGET_NAME|SDKROOT|SDK_VERSION|IPHONEOS_DEPLOYMENT_TARGET|SWIFT_VERSION|SWIFT_STRICT_CONCURRENCY|TARGETED_DEVICE_FAMILY|INFOPLIST_FILE|GENERATE_INFOPLIST_FILE|INFOPLIST_KEY_UILaunchScreen_Generation|INFOPLIST_KEY_UILaunchStoryboardName|INFOPLIST_KEY_UIRequiresFullScreen|INFOPLIST_KEY_UISupportedInterfaceOrientations[A-Za-z_~]*) = ' |
    sed -E 's/^[[:space:]]+//' | awk '!seen[$0]++'

plist="$(xcodebuild -showBuildSettings "$@" 2>/dev/null |
    sed -nE 's/^[[:space:]]+INFOPLIST_FILE = (.+)$/\1/p' | head -1)"
if [[ -n "$plist" && -f "$plist" ]]; then
    echo "== Info.plist keys ($plist)"
    for key in UILaunchScreen UILaunchStoryboardName UIRequiresFullScreen \
               UIRequiresFullScreenIgnoredStartingWithVersion UIApplicationSceneManifest \
               UISupportedInterfaceOrientations 'UISupportedInterfaceOrientations~ipad'; do
        value="$(/usr/libexec/PlistBuddy -c "Print :$key" "$plist" 2>/dev/null | tr '\n' ' ' || true)"
        printf '%s: %s\n' "$key" "${value:-<not set>}"
    done
else
    echo "== Info.plist: generated or not found; see INFOPLIST_KEY_* settings above"
fi
