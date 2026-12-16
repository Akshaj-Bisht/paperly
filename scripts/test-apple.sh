#!/bin/bash
set -euo pipefail
project=(-project Paperly.xcodeproj -scheme Paperly)
tools=$(mktemp -d)
xcrun simctl list runtimes
xcrun simctl list devices available --json > "$tools/devices.json"
device=$(python3 scripts/simulator.py < "$tools/devices.json")
xcrun simctl bootstatus "$device" -b
xcodebuild "${project[@]}" -showdestinations
xcodebuild "${project[@]}" -parallel-testing-enabled NO -destination "platform=iOS Simulator,id=$device" \
  -derivedDataPath "$PWD/build/Simulator" test
