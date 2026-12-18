---
name: paperly-gpui-platform
description: Build or troubleshoot the shared GPUI application, its native Linux/Windows targets, Rust/WASM web backend, GPUI renderer and platform adapters.
---

# Paperly Gpui Platform

1. Read ARCHITECTURE, DELIVERY, MIGRATION and STATUS. Keep old Swift app intact. Use actual official GPUI web/desktop documentation and inspect pinned example source; no invented APIs.
2. Pin mutually compatible gpui/gpui_platform revisions, Rust and Trunk, Cargo.lock. In browser first try stable single-thread documented API, disable default multithreading and verify cargo feature graph. Nightly shared-memory build only if necessary and tested with secure COOP/COEP, including offline. Don't assume GPU support.
3. Prove minimal GPUI rendering/input on actual Safari/PWA before feature expansion. Inspect WebGPU/WebGL2 backend, font loading, canvas and console; fallback explicitly supported renderer or show real error. No security flag hacks.
4. Keep paperly-core portable, paperly-ui shared, paperly-web and paperly-desktop platform entry points. Target features for Linux Wayland/X11 and Windows MSVC/D3D11; verify user's HD4000 capability and native runtime rather than assume. Android PWA first, no promised APK. Never use native fs/threads in browser.
5. Run actual build and test commands, inspect browser/native screenshots; keep physical iPad gate separate. Document pinned revision, backend, failures and next action. Do not switch frameworks without owner approval.
