---
name: paperly-pwa-delivery
description: Set up Trunk Rust WASM builds, HTTPS static hosting, service worker offline/update flow, Linux test screenshots and Android/iPad installation.
---

# Paperly Pwa Delivery

1. Read DELIVERY, ARCHITECTURE PWA, STATUS. Use pinned compatible versions, actual official GPUI example, no public repo/paid service/deployment without owner approval. Linux and Windows native build distinct.
2. Local Trunk LAN dev for fast reload; trusted network only; production HTTPS required for service worker. Stable production origin, no old development caches. Single-thread first; if threaded verify COOP/COEP and offline crossOriginIsolated.
3. Generate static release with local assets, hashed precache manifest includes WASM/JS/fonts/icons/PDF worker. Validate paths, base/scope/start_url and MIME. Install manifest/icon and worker. Serve correct worker/HTML cache headers and preserve old working version.
4. PWA update waits for durable saves, prompts reload/backup, failed update retains current app/cache/DB. Never clear user IndexedDB. Request persistence without guaranteeing, external backup. Actual offline-ready state, no fake status.
5. Linux CI fmt/test/clippy wasm check + Trunk release + Playwright browser tests/screenshots (GPUI GPU capability may block headless; honest status). Upload static build and reports, no notes/secrets. Owner iPad Safari Home Screen and Android Chrome install and Airplane Mode test. No Apple signing or Swift Playgrounds in new workflow.
6. Return actual URL only if authorized and deployed, commands/exit codes, artifacts and exact device steps. No claim installed until user confirms.
