# Development and personal distribution

## Constraints & ownership
Linux workstation cannot compile UIKit/PencilKit/SwiftUI using the normal Apple SDK. Native target compilation runs on a macOS GitHub Actions runner. Swift Playgrounds optional, not part of required workflow. GitHub standard hosted runners for public repos can be free; private repos have quotas/billing and policies may change. Never make a repo public or use paid compute without owner approval. A local Linux Swift compiler is optional and only useful for portable code/tests. User manages Apple Account, device pairing, installation, Developer Mode, VPN and renewal personally. Do not request or upload secrets/pairing files.

## Run a build

Push to main or use the [Paperly workflow](https://github.com/Akshaj-Bisht/paperly/actions/workflows/build.yml). Pull requests also run checks.

In GitHub, open **Actions → Paperly → the run for that commit**. To repeat, choose **Run workflow → main → Run workflow**. The workflow requires read-only repository contents. No signing, publishing or Apple credentials are used. If a step fails, retain the run URL and first build/test error. Do not upload any user data.

## Reproducibility

The workflow selects macos-15 and Xcode 26.3 through DEVELOPER_DIR. On that Mac environment run `bash scripts/generate.sh`, `bash scripts/package.sh` and `bash scripts/test-apple.sh` in order at the repository root. CI uses the workflow run number for the build version. The workflow boots an available iPad from simctl, preferring an A16 on the newest installed iOS runtime. It only uploads the IPA after simulator tests pass. The Release build uses generic iOS, iphoneos and arm64 with signing disabled. The package script checks the extracted archive, device family, metadata and Mach-O platform, then emits only the IPA, checksum and build information. A missing Xcode pin or simulator is a hard failure. Review the [runner inventory](https://github.com/actions/runner-images/blob/main/images/macos/macos-15-Readme.md) and [Apple compatibility table](https://developer.apple.com/support/xcode/) before changing pins.

Build-only dependencies are [XcodeGen 2.49.1](https://github.com/yonaskolb/XcodeGen/releases/tag/2.49.1) (MIT, project generation, SHA-256 checked), [actions/checkout v7.0.1](https://github.com/actions/checkout) and [actions/upload-artifact v7.0.2](https://github.com/actions/upload-artifact) (MIT, checkout and artifact retention, pinned commits). Recheck licenses, runner support, release hashes and generated settings on upgrades. The app has no third-party runtime packages.

## Retrieve and verify

Download **Paperly-unsigned-RUN_NUMBER** from the successful run’s Artifacts section. Extract the outer ZIP. In the extracted folder run `sha256sum -c SHA256SUMS` on Linux. Expect `Paperly-unsigned.ipa: OK`. Check build.txt against the intended commit and version. Keep the IPA intact and transfer it to Files.

## Owner installation and tests
- Check Settings → General → About → iPadOS Version first. The app targets 18.0 and above. Record the actual version and SideStore version with results.
- Follow the official [SideStore prerequisites](https://docs.sidestore.io/docs/installation/prerequisites.html) and [installation guide](https://docs.sidestore.io/docs/installation/install) for Linux initial installation (iloader or current supported installer), pairing, LocalDevVPN and Developer Mode. SideStore can require periodic pairing repair or signing refresh. Third-party tool behavior may change; no unsupported bypass. Do not jailbreak or use dubious certificates. Validate downloads via official project and available hashes.
- With Wi-Fi and LocalDevVPN on, open SideStore → My Apps → +, choose Paperly-unsigned.ipa in Files and personally sign/install using owner's account. Check actual iPadOS compatibility (no assumption that all versions or account configurations work); report exact errors without personal secrets.
- Test launch, add ink, save, close/reopen, background, Airplane Mode, page use. Confirm stable app identity on refresh and update; use exported backup before each experimental install/update. Free signing typically expires in 7 days and limits concurrent developer apps; track SideStore UI's actual remaining time. No promise of permanent installation or automatic refresh.
- If SideStore cannot install: inspect package/device team/app ID/entitlements and documented SideStore troubleshooting, try the minimum unsigned smoke-test app, not random certificates. Swift Playgrounds can be an optional temporary prototype route if installed, not a replacement for verified standalone distribution. Stop declaring delivery done; record owner blocker.

## Maintainability
Reproducible workflow, project source in Git; optionally tagged releases only with owner approval. Stable bundle identifier and version + monotonic build number (CI run number reasonable if owner agrees), archive SHA256. Document artifact name and retrieval. No monetization services. Keep device notes local; back up to Files / user-chosen drive, never Git or CI.
