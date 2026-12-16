---
name: paperly-build-and-delivery
description: Set up or troubleshoot Linux-to-iPad native compilation, XcodeGen, GitHub Actions macOS runners, simulator tests, unsigned device IPA artifact, and owner-managed SideStore sideloading.
---

# Build and delivery workflow
1. Read docs/DELIVERY.md and STATUS.md. Confirm repository state, owner permissions and target OS if known; verify current Xcode/runner compatibility. Never publish a repo, enable paid services or ask for credentials without approval.
2. Define source-controlled reproducible project and shared scheme. Prefer pinned XcodeGen or existing checked-in project, iPad device family, stable bundle ID, no unnecessary entitlements. Keep generated build outputs out of Git.
3. Linux runs portable tests only. CI uses macOS SDK runner with explicit toolchain/version diagnostics, test simulator discovered from available destinations, arm64 device build with CODE_SIGNING_ALLOWED=NO and CODE_SIGNING_REQUIRED=NO. Use actual errors, never skip failing tests quietly.
4. Package Payload/Paperly.app using real device build; validate plist, executable, Mach-O platform, device family, zip contents and hash. Upload unsigned IPA only plus metadata; unsigned does not mean directly installable. No fake IPA or simulator app.
5. Follow official SideStore Linux setup docs for owner-only actions. User handles Apple Account and pairing file, Developer Mode, VPN, sign/refresh. Do not collect secrets, jailbreak or use unknown certificates. Test minimal real device build before adding complex capabilities.
6. Provide exact artifact location, install steps and test request. Verify launch and backup/update/refresh via owner feedback; remain BLOCKED/NOT RUN otherwise. Personal free signing expiry and tool changes remain limitations.
