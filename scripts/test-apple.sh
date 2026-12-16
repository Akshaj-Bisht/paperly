#!/bin/bash
set -euo pipefail
xcode-select -p
xcodebuild -version
xcodebuild -showsdks
swift test
tools=$(mktemp -d)
curl -fsSL --retry 3 https://github.com/yonaskolb/XcodeGen/releases/download/2.49.1/xcodegen.zip -o "$tools/gen.zip"
echo "85a9fc411a8d0c1679093b9cd56f6cc4d6b360758eb8a0819cc730e10730f63b  $tools/gen.zip" | shasum -a 256 -c -
unzip -q "$tools/gen.zip" -d "$tools"
"$tools/xcodegen/bin/xcodegen" generate
project=(-project Paperly.xcodeproj -scheme Paperly)
xcodebuild -list -project Paperly.xcodeproj
test -f Paperly.xcodeproj/xcshareddata/xcschemes/Paperly.xcscheme
xcrun simctl list runtimes
xcrun simctl list devices available --json > "$tools/devices.json"
device=$(python3 scripts/simulator.py < "$tools/devices.json")
xcrun simctl bootstatus "$device" -b
xcodebuild "${project[@]}" -showdestinations
xcodebuild "${project[@]}" -parallel-testing-enabled NO -destination "platform=iOS Simulator,id=$device" \
  -derivedDataPath "$PWD/build/Simulator" test
