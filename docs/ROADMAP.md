# Milestones and agent coordination

A successful desktop GPUI build or Chromium screenshot is not proof of Safari support. A gate that requires owner hardware remains blocked until tested. Implement small increments; continue unrelated work only with explicit blocker status.

| Phase | Deliverable | Gate |
|---|---|---|
| 0 — GPUI web feasibility | Pinned working WASM startup, one page with pen events, basic visible stroke/erase/undo/save/export, installable offline shell, LAN + HTTPS instructions | Actual Safari + Home Screen on owner's iPad launches GPUI renderer, Pencil strokes and touch/palm rules acceptable, save/reopen + Airplane Mode test; Linux release build & browser evidence |
| 1 — Writing MVP | Library with real one-page notebooks, colored/width tools, ruled/blank, zoom, gestures, persistent vector edits and backup | Data survives reopen/reload/page changes, failure tests, physical handwriting, basic UI responsive |
| 2 — Multipage | Pages, folder tree, thumbnails, templates, lasso/partial erase, continuous scroll fallback | Independent page revisions, rapid navigation/reorder/duplicate/trash, 200-page profile; actual iPad input and no wrong-page ink |
| 3 — PDF | Local import/render/export, independent ink, image placements if stable | Rotated/mixed-size PDF markers align, original bytes intact, export opens in Files, works offline |
| 4 — Reliability | Versioned editable archive, validation, recovery, migration safe, PWA upgrades retaining notes, external backup | Corrupt/duplicate/oversize import rejected, valid round trip remains editable, failure/upgrade/restore tests |
| 5 — Stable | Markdown support, native desktop and Android PWA release, responsive polish, accessibility, docs | Owner on-device and native desktop checks pass; actual Linux CI, browser and physical evidence, known limitations documented |

## Optional parallel roles
Only if owner authorizes parallel agents and tool supports it; otherwise sequential lead. Use separate branches/worktrees, non-overlapping ownership and agreed interfaces before edits.
- Lead/GPUI web platform: workspace, pinned dependency/toolchain, startup, interface contracts, integration, go/no-go gate.
- Drawing engineer: paperly-core ink geometry/history, paperly-ui custom element, web pointer adapter. Coordinate with UI/storage; inspect actual GPUI backend.
- UI engineer: GPUI Library/Editor chrome/Page drawer/Settings, design and responsive/focus/accessibility. Don't fork a second UI framework.
- Storage engineer: browser adapter, schema/revisions, backup validation, migration. Keep Ink model interface stable.
- PDF engineer: PDF.js/export bridge, page geometry, local assets, tests.
- Delivery/QA engineer: Trunk/static HTTPS, manifest/service worker/offline update, Linux CI and Playwright screenshots, physical test instructions.
Lead reviews diffs, contracts, actual logs and screenshots, merges only when safe; no same-file concurrent edits, no silent overwrites. Record blockers and request owner-only checks individually. No fake implementations or visual screenshot generation.

## Prompts for subsequent phases
- "Implement Phase 1 using GPUI UI and ink/storage skills; prove editable data survives reopening and inspect real browser screenshots."
- "Implement Phase 2 with stable IDs and lazy page rendering; profile 200-page synthetic notebook and test rapid page switching. Preserve any pending ink."
- "Implement Phase 3 with PDF geometry/asset tests including rotation and mixed size; no remote files or destructive conversion."
- "Implement Phase 4 with storage/PWA skills and validate offline update + duplicate/malformed restore. Never clear users' DB."
- "Run Phase 5 acceptance and physical verification. Fix actual defects, label unverified tests and provide a deployable static build, not IPA."

## Insert milestones after handwriting first
After phases 0–1, add a separate native Linux desktop smoke target using shared UI/core, then implement plain Markdown editor in shared library alongside phases 2–3 (no hybrid yet). Windows native and Android PWA smoke checks follow; full cross-platform polish and packaging before stable. Desktop/Markdown failures do not invalidate already working iPad handwriting; track each independently. Later v1.x optional sync design after data integrity and backup; no forced accounts/server. Hybrid editor is future; portable manifest supports typed content now.

Additional role: Markdown/portability — own shared Document kind, safe preview, GPUI text input, native file open/save conflict handling, plain .md and archive interchange. Optional sync later, no network before approval. Coordinate schemas with storage lead.
