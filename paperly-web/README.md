# Paperly handwriting prototype

One local ruled or blank page. Write with a Pencil or mouse. A finger pans and two fingers zoom. Fit resets the view. The dot cycles through ink colors and the line cycles through widths. Page options includes finger drawing, ruling and editable backup. Open with an empty URL fragment for the original page. A restored copy has its own fragment URL. Bookmark that URL and keep an external copy.

This is an experiment. Use synthetic notes until the device and recovery checks pass. Browser data can be lost or isolated by changing origin, clearing data, storage pressure, or switching between Safari and Home Screen. Wait for Saved before closing and verify your download in Files. Abrupt termination can lose pending work. After a conflict download your current ink before reloading.

## Build on Linux

Use rustup with the pinned toolchain and Trunk 0.22.2 on PATH. Run from this directory. Cargo.lock pins the standalone GPUI repository, including the single-thread web platform. IBM Plex Sans Regular and its OFL license are copied from the same revision. Trunk uses wasm-bindgen CLI 0.2.130. There is no runtime CDN.

```sh
export CARGO_BUILD_JOBS=2
cargo fmt --all --check
cargo test --locked -p paperly-core
cargo clippy --locked -p paperly-core --all-targets -- -D warnings
cargo check --locked --target wasm32-unknown-unknown -p paperly-web
trunk serve --address 127.0.0.1 --port 8080
```

For temporary testing on a trusted LAN use `trunk serve --address 0.0.0.0 --port 8080` and the laptop address from `ip -br -4 addr`. HTTP on a LAN does not test offline installation. Development builds do not register a service worker. Use a different origin for release testing.

## Release and acceptance

```sh
npm ci
npx playwright install chromium webkit
./scripts/check.sh
```

Use a compatible Linux browser environment with Playwright dependencies. The check script builds and serves a local release on loopback port 8097, runs both browsers and saves synthetic screenshots under artifacts. To build only, run `./scripts/release.sh`. It runs Trunk and generates the offline worker from the exact dist files. Serve only dist/ at the root of the approved stable HTTPS origin with application/wasm for Wasm, no-cache for HTML, worker and unversioned web assets. No deployment is configured. To test the local build separately, serve dist on 127.0.0.1:8097 with Python's http.server, then run `OFFLINE=1 node tests/editor.mjs`.

The worker waits for all old clients to close. Back up, wait for Saved, close all windows and reopen online for updates. Old caches are retained. Initial installation needs network access. Verify an actual offline reload before relying on it.

## Prototype data

IndexedDB paperly-web version 1 stores one JSON string per key in ink. Each write compares the entire previous snapshot in the same read-write transaction. A stale tab cannot overwrite another tab's save. There is no automatic merge. Download ink exports the latest in-memory snapshot, including pending edits for emergency recovery. Restore as copy validates the file in Rust and inserts under fresh IDs. Only paperly-ink JSON version 1 is accepted, with 600 × 848 logical points, 4096 strokes and 100000 total samples per page, 16 MB file limit. Version 1 stores pressure when reported and uses fixed pen widths. This temporary format is separate from the future typed .paperly ZIP and legacy Swift files. Retain the JSON reader when adding those formats.
