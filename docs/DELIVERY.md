# Linux development and PWA distribution

## Toolchain on CachyOS
User may have already installed rustup. Verify before installing. Do not run package changes automatically without owner's permission. Commands for owner:
```bash
sudo pacman -Syu rustup
rustup default stable
rustup component add rustfmt clippy rust-analyzer
rustup target add wasm32-unknown-unknown
rustc -V
cargo -V
rustup target list --installed
# Trunk, if not already available:
cargo install trunk --locked
trunk --version
```
If cargo-installed binaries aren't on zsh PATH, add ~/.cargo/bin once in appropriate shell configuration. Arch rustup package manages rustup binary via pacman; toolchains via rustup. On older 8GB/HDD laptop, avoid unnecessary full upstream build; use pinned prebuilt tools via trusted source if available, and limit cargo jobs (e.g. CARGO_BUILD_JOBS=2) or reuse target cache, don't arbitrarily disable optimization. Verify linker and build dependencies required by selected GPUI web crates. Pin tested Rust and Trunk version in repo/scripts.

## Phase 0: prove GPUI web first
Read official GPUI web docs: https://gpui.rs/docs/platforms/web/
- Select released compatible gpui/gpui_platform versions or exact official Git revision with working web backend; inspect Cargo features, actual example code and toolchain. Do not assume latest Zed and standalone GPUI paths are identical.
- Official gallery currently documents commands from GPUI source root:
```bash
script/sync-lockfile crates/gpui_platform_web/examples/hello_web
cd crates/gpui_platform_web/examples/hello_web
trunk serve
```
Paths are version-dependent; inspect checkout and follow docs of pinned revision. Upstream gallery selects nightly + rust-src for multithreaded build. Avoid building the whole Zed app. Verify Hello world can open and render in iPad Safari before integrating note UI.
- For Paperly start single-threaded stable web, if supported by pinned version: gpui_platform default-features=false and documented single_threaded_web() constructor. Verify dependency feature unification (cargo tree -e features), renderer feature flags, runtime canvas creation and fonts. Provide usable startup error screen outside canvas if GPU unavailable/context loss. Use WebGPU/WebGL2 per official backend support; no blanket assumption Safari/installed PWA supports exact backend.
- If required, opt into verified nightly version, wasm32 target and rust-src per upstream guide; use COOP same-origin + COEP require-corp for threaded builds on HTTPS. Test crossOriginIsolated, SharedArrayBuffer and worker bootstrap online/offline. All required assets local/cross-origin headers correct. Do not require browser flag hacks or disable security. If neither build works on target iPad, report blocker and discuss fallback architecture before proceeding.

## Rapid development
Trunk from web workspace/appropriate root containing index.html and Cargo manifest/Trunk.toml:
```bash
trunk serve --address 0.0.0.0 --port 8080
ip -br -4 addr
```
Verify flags with trunk serve --help. Connect iPad and Linux to same trusted network, open http://LAPTOP_LAN_IP:8080 (replace placeholder) in Safari. Avoid exposing dev server to public internet or untrusted LAN. Only temporary UI/ink checks on plain HTTP; service workers and optional secure APIs unavailable at LAN IP over HTTP. Trunk rebuilds and reloads browser; do not promise React-style state-preserving hot reload. Keep service worker unregistered in dev mode or use separate dev origin/profile so it doesn't serve old code. Do not clear production storage to fix development. Use committed synthetic fixture notes exclusively for tests.

## HTTPS install (production-like)
Use a static HTTPS host on a stable origin (owner already uses Vercel; select an appropriate existing domain/subdomain or other static host with correct headers and no paid service by default). Owner approves public deployment or chooses private access (e.g. existing Tailscale HTTPS setup if appropriate; not a prerequisite). Do not conflate development origin and production notes or include notes in static assets. No server-side Rust processing necessary.
- Build `trunk build --release` with verified output directory (usually dist/). Run actual release build; confirm index.html, Wasm and JS assets, fonts, offline manifest, service worker and icons. Serve correct base path + MIME; prefer dedicated site root, build process produces actual hashed file list for cache. No runtime essential CDN. If hosted under path prefix, manifest scope/start_url, worker scope, asset URLs and SPA fallback all match. Browser fetches HTTPS app and stores notes locally. Hosting only distributes code, not note data.
- Verify service worker registration/install/activation/cache in release, open app online until "Offline ready" is true (actual cache readiness + offline load test, not navigator.onLine alone), Safari Share -> Add to Home Screen -> Open as Web App -> Add (menu may vary by OS). On installed app, check origin/state, write and save, close app, Airplane Mode and launch again. Keep same hostname/scheme/port for everyday use. Verify after updates. Tab and standalone storage can differ; export from source context and import into target if needed.
- Offline note access not permanent guarantee: quotas, eviction, user Clear Website Data or origin changes can remove/isolate notes. Request persistent storage without claiming success unless granted; prompt external Files backup.
- With single-thread build no COOP/COEP requirement for shared memory. If multithreaded use those headers on navigation and cache responses; verify isolated offline. Configure security headers and MIME appropriate to build (CSP must allow browser WASM execution and only required workers/assets). Avoid broad permissive settings or external script/CDN. No private repo visibility change or deployment without owner approval.

## Linux CI and quick feedback
- Pin tools/dependencies/actions; GitHub Actions ubuntu runner or local equivalent. Minimal permissions contents: read; no credentials for build. Cache controlled by lockfile/toolchain. Build pure core tests (cargo fmt --check, cargo test -p paperly-core --locked, cargo clippy -p paperly-core --all-targets); wasm target check for web app and actual Trunk release build. Test browser smoke with Chromium and WebKit if available; GPUI GPU capability differences may block headless renderer (record as blocked; try supported environment, don't fake test passes). Use GPUI tests when supported; custom canvas accessibility selectors may not expose every element.
- Node/Playwright for browser test only; install pinned via package manager lockfile, playwright install chromium webkit and requisite system dependencies per docs. Run test with local serve and production-like HTTPS/offline path as necessary. Screenshot actual app (landscape/portrait/library/editor/settings) and inspect before final report. Test coordinate inputs with known viewport and stable action IDs/test hooks, not random clicking; test hooks only compiled/enabled for test builds. Do not mistake Playwright WebKit for real iPad Safari or synthetic pen for Apple Pencil.
- Upload build dist, screenshot/test report and build metadata artifacts; use local CLI/agent to fetch and inspect. Separate optional owner-authorized deploy job. No build artifact contains personal notes. Keep exact commands and actual output in STATUS.md.
- Release update: versioned hashed cache manifest; prompt only after current notes committed, support backup first, verify old/new worker upgrade offline and note persistence. No auto purge IndexedDB. App installation once; future builds fetched from stable URL, no files to transfer or IPA renewal.

## Native GPUI desktop targets (after web handwriting gate)
- On CachyOS install GPUI's current Linux dependencies only as needed (official docs): `sudo pacman -Syu --needed gcc pkgconf fontconfig wayland libxkbcommon libxcb libxkbcommon-x11 vulkan-icd-loader`. Existing packages/driver may suffice; verify no unnecessary upgrades without owner approval. Actual Lenovo G580 Intel HD4000 has limited Vulkan support; test compatible OpenGL/Vulkan adapter and Wayland/X11 backend with real GPUI example before declaring native works. Do not recommend hardware changes or broad driver hacks. Use supported graphics path; report GPU blocker and fallback to browser if applicable. Native target enables compatible wayland/x11 features; browser build uses separate target features and wasm target, avoid desktop-only deps leaking into WASM. Use cargo run -p paperly-desktop based on actual package name.
- Windows: native GPUI Win32/D3D11 target, use supported MSVC/SDK toolchain on Windows CI or machine. Build reproducible x86_64 Windows release artifact, verify prerequisites and real launch; no guarantee based on Linux compilation alone.
- Linux packaging later: binary/archive with supported runtime deps, optional desktop entry/app icon, no mandatory distro package. Windows portable binary/archive first. Native signing/distribution if desired later, not an Apple requirement.
- Android: use same static HTTPS web PWA through Chrome's Install web app option; verify touch input, offline storage, file import/export and responsive layouts on actual device. Stylus availability differs. Native Android APK only after GPUI native target support matures or explicit architecture decision; not promised by current upstream docs.
- User workflow: on Linux use cargo/Trunk, local native builds/screenshots and browser Playwright; test only platform-specific features on iPad/Android/Windows. Markdown files edit natively, export standard .md or full .paperly; browser notes use independent local storage. Optional cross-device sync later.
