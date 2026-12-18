# Paperly Rust PWA repository instructions

## Objective and sources of truth
Make a dependable, fast, local-first cross-platform handwriting-first notebook and Markdown editor, delivered as a native GPUI desktop app plus HTTPS installable mobile PWA. Priorities: notes must not be lost, natural writing, simple UI, offline use, convenient Linux iteration. Read docs/PRODUCT.md, DESIGN.md, ARCHITECTURE.md, MIGRATION.md, DOCUMENT_FORMAT.md, DELIVERY.md, ROADMAP.md, TESTING.md, STATUS.md and relevant project skills. Current compiler output and first-party API docs take precedence over guessed syntax. Record deviations and migration implications.

## Non-negotiable
- Rust + GPUI native desktop and browser target via Wasm, GPUI rendering for UI and ink; Canvas 2D overlay only when the tested GPUI renderer requires it. Minimal semantic DOM for web integration/accessibility. Rust owns domain, geometry, strokes, history and persistence contracts. Small JavaScript adapters for standard browser APIs/PWA/PDF integration are permitted. No native iOS SDK/signing workflow; Android PWA initially, no obligatory backend or independent custom GPU renderer for MVP. No fake UI.
- Do not clone Goodnotes/Notability pixels/assets; keep Paperly's original minimal stationery design, colors and icons. Accessible buttons, labels, actual data, no filler.
- No mandatory accounts/cloud/subscription/ads/AI/OCR/telemetry; no remote uploads of notes. Works fully offline after first verified HTTPS install/cache. All required assets local to app origin, including PDF worker/fonts/codecs. Avoid external CDN dependencies at runtime.
- Retain stable page/notebook UUIDs and editable vector strokes. Never overwrite unreadable content with empty. Do not clear IndexedDB, CacheStorage indiscriminately or delete prior Swift data. Backup and restore from first usable build. No false Saved state before transaction complete. Browser persistence can be revoked/cleared; explain data risk.
- Maintain stable production origin and versioned format; Safari tab/home screen may differ in data storage. No unapproved new deployment origin, public repo, paid services, account access, native project deletion. Preserve user's changes.
- Treat imported files as untrusted; validate ZIP paths/size/ratios/IDs/schema, PDF/image sizes; sanitize filenames, no raw HTML injection, no eval of user content, no private notebook data in logs, tests or deployed artifacts.

## Engineering
- Pinned toolchain in rust-toolchain.toml (stable single-threaded web first; nightly only if justified), committed Cargo.lock for app; pin Trunk matching crates, record commands and versions. Pin browser/PDF/ZIP dependencies; prefer minimal wasm-compatible libraries and document license/security/maintenance. Do not commit target/, screenshots of private material, build caches or real notes.
- Keep pure Rust crate paperly-core with no DOM/WASM-only dependency boundary; test natively. paperly-ui owns shared GPUI UI; paperly-web and paperly-desktop own platform adapters. Avoid platform fs or threads in wasm32; separate web adapters. Don't use blocking I/O or expensive work per event. Feature-detect optional APIs.
- Avoid rebuilding GPUI view trees for every pointer sample. Collect samples into a stable mutable drawing session, invalidate/paint once per animation frame using the supported GPUI window API or browser animation frame bridge, commit stroke once, schedule durable transaction, surface UI state only as needed. No full-page image raster as canonical ink.
- Use same coordinate transform for templates/PDF/ink/selection/export; fixed logical units, DPR-aware canvas. Touch arbitration is explicit; ignore palm/finger marks in pencil-only mode, support pinch/pan with documented fallback. Do not globally block scrolling/zoom.
- Local dev via Trunk (verify syntax and network binding), Cargo checks, Linux Playwright screenshots. Static release build only, validated HTTPS origin for offline PWA. No mandatory Mac.
- Every visible action works. UI keyboard/focus/VoiceOver labels; >=44px regular touch targets where possible; responsive and safe areas. Test actual screenshots. Use synthetic notes.

## Workflow
1. Inspect git status and kit; isolate new implementation as in MIGRATION.md. Choose smallest milestone.
2. Implement vertical slice with tests and docs. Avoid scaffolding that won't run.
3. Run cargo fmt/test/clippy, wasm build, browser tests, capture/inspect screenshots. Report concrete evidence. A Linux WebKit run is not actual iPad Safari/Apple Pencil testing.
4. Request explicit device-only check and explain why; no claim passed before owner confirmation. Keep unverified gates visible.
5. Review data loss, performance, gestures, offline update, errors, accessibility, dependencies and diff. Update STATUS.md.
6. Do not mark v1.0 stable while severe data/ink/offline bugs or required hardware gates are unresolved.

## Confirmed cross-platform contract
- Separate Notebook and Markdown documents in one library; preserve plain UTF-8 .md files on desktop and import/export in web. Hybrid editing postponed, but versioned .paperly manifest must distinguish typed contents (ink pages, Markdown, assets) safely. Don't invent proprietary Markdown syntax or embed images without retaining original bytes. No fake convert of PKDrawing.
- Shared pure core / command and repository contracts; native desktop adapter uses transactional/atomic files, web adapter IndexedDB. Standard .md files remain standalone on disk. Different storage locations do not synchronize automatically; manual export/import initially. Sync later, optional and explicitly configured, conflict-aware and privacy-preserving.
- Linux & Windows native GPUI targets; Android/iPad web target. Android native not assumed; test actual mobile browsers. Observe HD4000 GPU capability and test native backend on user's machine; no promise of functioning renderer until verified. Do not require all desktop features on day one; handwriting gate first.
