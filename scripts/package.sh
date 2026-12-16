#!/bin/bash
set -euo pipefail
xcodebuild -project Paperly.xcodeproj -scheme Paperly -configuration Release \
  -destination 'generic/platform=iOS' -sdk iphoneos -derivedDataPath "$PWD/build/Device" \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=NO CURRENT_PROJECT_VERSION="${GITHUB_RUN_NUMBER:-1}" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
app="$PWD/build/Device/Build/Products/Release-iphoneos/Paperly.app"
stage=$(mktemp -d)
mkdir "$stage/Payload"
ditto "$app" "$stage/Payload/Paperly.app"
(cd "$stage" && zip -qry Paperly-unsigned.ipa Payload)
cd "$stage"
unzip -t Paperly-unsigned.ipa
unzip -q Paperly-unsigned.ipa -d check
app=check/Payload/Paperly.app
test -x "$app/Paperly"
plist() { plutil -extract "$1" raw -o - "$app/Info.plist"; }
test "$(plist CFBundleIdentifier)" = me.akshajbisht.paperly
test "$(plist CFBundleExecutable)" = Paperly
test "$(plist DTPlatformName)" = iphoneos
test "$(plist MinimumOSVersion)" = 18.0
test "$(plutil -extract UIDeviceFamily json -o - "$app/Info.plist")" = '[2]'
test "$(xcrun lipo -archs "$app/Paperly")" = arm64
xcrun vtool -show-build "$app/Paperly" | tee platform.txt
grep -Eq 'platform[[:space:]]+IOS[[:space:]]*$' platform.txt
test -z "$(find check ! -path check ! -path check/Payload ! -path "$app" ! -path "$app/*" -print)"
test -z "$(find check \( -name '*.mobileprovision' -o -name _CodeSignature -o -name '*.p12' -o -name '*.drawing' -o -name '*.paperly*' \) -print)"
shasum -a 256 Paperly-unsigned.ipa > SHA256SUMS
shasum -a 256 -c SHA256SUMS
{
  echo "Commit ${GITHUB_SHA:-local}, XcodeGen 2.49.1"
  xcodebuild -version
  plist CFBundleVersion
  cat platform.txt
} > build.txt
cd - >/dev/null
mkdir -p build/artifacts
cp "$stage"/{Paperly-unsigned.ipa,SHA256SUMS,build.txt} build/artifacts/
