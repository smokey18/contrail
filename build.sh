#!/bin/sh
set -e
cd "$(dirname "$0")"
app="build.noindex/Contrail.app"
swift build -c release
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
xcrun actool AppIcon.icon --compile "$app/Contents/Resources" --app-icon AppIcon --platform macosx \
    --minimum-deployment-target 14.0 --output-partial-info-plist build.noindex/icon.plist > /dev/null
cp Info.plist "$app/Contents/Info.plist"
vtool -set-build-version macos 14.0 "$(xcrun --show-sdk-version)" -replace \
    -output "$app/Contents/MacOS/Contrail" "$(swift build -c release --show-bin-path)/Contrail"
codesign --force --sign - "$app"
touch "$app"
echo "Built $app"
