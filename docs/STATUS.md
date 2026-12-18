# Rust GPUI web implementation status

The one-page feasibility prototype lives in paperly-web/. This working tree started with an uncommitted specification kit, no Git remote and no Swift sources. No deployment or native data migration has occurred.

| Phase | Code | Linux core/WASM | Browser/CI | Real Safari tab | Installed iPad PWA | State |
|---|---|---|---|---|---|---|
| 0 | one-page prototype | core and release Wasm pass | Linux Chromium + WebKit offline pass, CI not run | not run | not run | hardware gate open |
| 1 | not started | not run | not run | not run | not run | pending |
| 2 | not started | not run | not run | not run | not run | pending |
| 3 | not started | not run | not run | not run | not run | pending |
| 4 | not started | not run | not run | not run | not run | pending |
| 5 | not started | not run | not run | not run | not run | pending |

## Decisions and gates
- GPUI + Rust chosen by owner, native Linux/Windows + WASM PWA iPad/Android; no Dioxus. Stable single-threaded build verified on Linux with WebGL2 fallback; optional nightly multithreaded only if justified. GPUI Safari and pen support unverified.
- Mobile distribution is browser PWA, not a native mobile app; desktop is native GPUI. No Swift/Xcode/IPA required for new version. Preserve native repo, export and notes. New separate workspace in paperly-web/.
- Canvas native GPUI rendering first; narrowly scoped web pointer bridge where needed. Canvas 2D overlay fallback if proven necessary; not an independent second frontend.
- IndexedDB on web, file-backed desktop repository, versioned common archive, external backup, HTTPS stable origin. Persistent storage not guaranteed; actual browser context/origin may isolate notes.
- Host/provider, visibility and publishing require owner's choice/approval; no server or paid plan assumed. Exact iPadOS/Pencil model and device support to verify.
- 200-page goals provisional; real measurements and UX acceptance required.

## Repository migration · 2026-12-18

The Rust workspace replaces the Swift app on main. The swift-legacy branch preserves the complete previous tree at cb2fb60, including the Apple workflows and build instructions. This source change does not migrate any notes or deploy the PWA.

## Phase 0 · 2026-12-18 · initial local checks

- CachyOS Linux x86_64, Rust/Cargo 1.100.1, wasm32-unknown-unknown, standalone GPUI 0.3.0 and gpui_platform at a91d14f90fc2b3f4d20839224eb58199d550e103, wgpu 31, Trunk 0.22.2, wasm-bindgen 0.2.130, Playwright 1.66.1. Both GPUI default feature sets disabled. Cargo feature tree has no multithreaded feature. No nightly, shared memory or Canvas 2D ink overlay.
- Rust owns page geometry, samples, undo/redo, pen and whole-stroke erase, validation and GPUI paint paths. The platform converts touch to ordinary input without preserving the pen fields needed here. A scoped surface uses pointer capture and coalesced events, forwards web-sys PointerEvents to Rust and schedules one invalidation per animation frame. The GPUI tool shelf uses aligned semantic HTML buttons for keyboard and accessible names. The header, file controls, status and settings are browser integration. Verify VoiceOver on device.
- Browser storage uses serialized IndexedDB transactions comparing the complete previous snapshot. Keep the original URL fragment for each restored page. A temporary versioned JSON ink backup supports emergency download and restore under new IDs. This is not the future typed .paperly archive. Preserve the reader when migrating. No Swift or PKDrawing import. Backup externally before switching containers or origins.
- From paperly-web/, cargo fmt --all --check, cargo test --locked -p paperly-core (3 tests) and cargo clippy --locked -p paperly-core --all-targets -- -D warnings passed with exit 0. Used CARGO_TARGET_DIR=target/core to isolate native checks. Initial Wasm compile found an ambiguous View import, fixed. trunk build --locked exited 0. Debug Wasm 82,964,109 bytes. Tested current web assets on loopback at port 8097. No production host or CI execution.
- Chromium 161.0.8219.4 selected WebGL2 via SwiftShader. WebKit 27.2 selected WebGL2 on Linux. Both showed a real GPUI canvas 820 × 1128 at 820 × 1180 and retained synthetic ink after reload. Chromium logged PASS before the combined process was terminated during WebKit startup. Separate node tests/editor.mjs webkit exited 0, including stale-write and synthetic pen tests. Playwright's Ubuntu WebKit build needed user-local ICU 74, libxml2, harfbuzz-icu, libmanette and libhyphen extracted from checksum-verified Ubuntu Noble packages into its own WPE sys/lib. First launches timed out under disk load. Linux WebKit reported a generic Apple GPU adapter string. This is not an Apple hardware result.
- Final verification from paperly-web/ exited 0 for `cargo check --locked -p paperly-web --target wasm32-unknown-unknown`, `cargo clippy --locked -p paperly-web -p paperly-ui --target wasm32-unknown-unknown -- -D warnings`, `cargo fmt --all --check`, `CARGO_BUILD_JOBS=2 ./scripts/release.sh` and `./scripts/browser.sh`. The first release Cargo process received SIGTERM. The resumed Trunk release and a fresh bundle including the recovery control both completed. Release Wasm is 10,862,093 bytes. The generated worker precaches nine local files, waits for previous clients to close and leaves old caches intact. No HTTPS deployment or upgrade test.
- Both release browsers passed drawing, stroke erasing, undo/redo, saving, reload, JSON download, restored-copy ID and sample checks, touch exclusion, pointer cancellation, synthetic pen with palm, offline reload/write/reload, stale-write refusal, unreadable-record protection and raw recovery download. Offline means Playwright context offline against a loopback server. It does not verify Airplane Mode, installation or a cold process restart. The added diagonal stroke was visible after offline reload in both engines.
- Inspected actual synthetic screenshots under paperly-web/artifacts/{chromium,webkit}-{empty,portrait,landscape,narrow,offline}.png at 820 × 1180, 1180 × 820 and 360 × 740. Ink stayed aligned and the tool shelf fit. Artifacts and build output are ignored by Git.
- Limits include fixed-width rendering with optional pressure recorded, no tilt, no pen latency measurement, one page per URL, no library, no automatic conflict merge and no verified update or eviction recovery. Do not use as the only copy of notes. Real Pencil, palm behavior, safe areas, hardware acceleration and offline cold launches remain unverified. No Android, native desktop or Markdown work before the handwriting gate.
- Owner check after approving a stable HTTPS origin: record iPadOS and Pencil model, open in Safari, install via Add to Home Screen and open standalone. In both contexts check fast diagonals, tiny dots, corners, resting palm, drag and pinch, Fit, rotation, split view, erase, undo and redo. Wait for Saved, cold reopen and verify alignment. Back up to Files and restore a separate editable copy. After caching, repeat cold launch, writing, saving and reopening in Airplane Mode. Report any missing strokes, lag or unwanted touch marks. Tab and installed storage can differ.

## Agent update template
Date / commit:
Phase:
Changes:
GPUI revision / toolchain / renderer:
Commands / test exits / screenshots:
Actual browser and physical iPad evidence:
Unverified / failures / risks:
Owner-only next action:
Decision deviations/migration:
Next smallest task:

- Owner confirmed separate Markdown files and handwritten notebooks in one library, hybrid later, optional sync later after handwriting and local storage, Android PWA first. .paperly format structurally supports both types; first editor must not drop unsupported mixed content. No native Android promise. Native desktop GPU and Windows/Android device checks NOT RUN.
