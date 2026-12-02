#!/usr/bin/env bash
# Lists code and resource lines that may assume a fixed device, screen, orientation
# or idiom. Read-only. Every match must then be classified by hand: a match is a
# lead, not a defect.
#
# Usage: audit-layout-assumptions.sh [project-root]
# Output: tab-separated lines: category<TAB>file:line<TAB>source text
set -euo pipefail

root="${1:-.}"
cd "$root"

# Build output, dependencies and VCS data: report them separately if needed.
excludes=(--exclude-dir=.git --exclude-dir=build --exclude-dir=.build --exclude-dir=DerivedData
          --exclude-dir=Pods --exclude-dir=Carthage --exclude-dir=SourcePackages
          --exclude-dir=node_modules --exclude-dir=.swiftpm)
code=(--include='*.swift' --include='*.m' --include='*.mm' --include='*.h'
      --include='*.c' --include='*.cpp' --include='*.hpp')

scan() { # category, extended regex, include globs...
    local category="$1" pattern="$2"; shift 2
    grep -rnE "${excludes[@]}" "$@" -- "$pattern" . 2>/dev/null |
        while IFS= read -r line; do
            printf '%s\t%s\t%s\n' "$category" "${line%%:*}:$(cut -d: -f2 <<<"$line")" \
                "$(cut -d: -f3- <<<"$line" | sed -E 's/^[[:space:]]+//' | cut -c1-160)"
        done || true
}

scan main-screen 'UIScreen\.main|\[UIScreen mainScreen\]|UIScreen\.screens' "${code[@]}"
scan orientation 'UIDevice\.current\.orientation|\[\[UIDevice currentDevice\] orientation\]|statusBarOrientation|interfaceOrientation|UIInterfaceOrientationIs(Landscape|Portrait)|UIDeviceOrientationIs' "${code[@]}"
scan idiom 'userInterfaceIdiom|UI_USER_INTERFACE_IDIOM' "${code[@]}"
scan fixed-device-size '(==|!=|<=|>=|<|>)[[:space:]]*(568|667|736|812|844|852|874|896|926|932|956)([^0-9]|$)|(320|375|390|393|402|414|428|430|440)\.0?[[:space:]]*\)' "${code[@]}"
scan device-model 'utsname|hw\.machine|"iPhone[0-9]+,[0-9]+"|modelIdentifier' "${code[@]}"
scan symmetric-safe-area 'safeAreaInsets\.(left|right|top|bottom)[[:space:]]*\*[[:space:]]*2' "${code[@]}"
scan legacy-layout-guide 'topLayoutGuide|bottomLayoutGuide' "${code[@]}"
scan bar-height-literal '(statusBarHeight|navBarHeight|tabBarHeight|toolbarHeight|homeIndicator)[A-Za-z]*[[:space:]]*[:=][^=]' "${code[@]}"
scan custom-bar 'UIToolbar\(|UINavigationBar\(|UITabBar\(|\[\[UIToolbar alloc\]|\[\[UINavigationBar alloc\]|\[\[UITabBar alloc\]' "${code[@]}"
scan launch-cached-size 'static (let|var) [A-Za-z]*(screen|Screen|width|Width|height|Height)[A-Za-z]* *[:=]' "${code[@]}"
scan window-from-screen 'UIWindow\(frame:' "${code[@]}"
scan interface-builder 'customClass="UIToolbar"|customClass="UITabBar"|<toolbar |<tabBar |<navigationBar ' --include='*.storyboard' --include='*.xib'
scan plist-full-screen 'UIRequiresFullScreen' --include='*.plist' --include='*.xcconfig' --include='*.pbxproj'
scan plist-orientations 'UISupportedInterfaceOrientations' --include='*.plist' --include='*.xcconfig' --include='*.pbxproj'
