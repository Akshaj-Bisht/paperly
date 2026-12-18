# Product scope

## Goal
A handwriting-first digital notebook for college notes, equations, figures and lecture PDFs. Target A16 11-inch iPad + Apple Pencil (exact pencil/OS to verify). Native Linux and Windows desktop apps for typing/Markdown and handwriting with compatible pointer devices, iPadOS and Android as installable PWAs on supported browsers. macOS optional later. The owner wants instant, low-friction Linux agent development and Safari home-screen installation without subscriptions or re-signing. No unnecessary features.

## P0: feasibility spike / version 0.1
- Actual canvas drawing in Safari using pointer events; pen/finger/mouse distinguishable when reported. Pencil-only toggle; finger pan/pinch in writing mode; mouse draws on desktop, optional finger-drawing mode.
- One blank/ruled page, color/width choices, pen and stroke eraser, undo/redo, zoom/pan. Pressure and tilt only if hardware/browser exposes usable data; constant-width fallback (including Apple Pencil USB-C without pressure). Smooth lines without invented samples or excessive smoothing.
- Save vector strokes and page metadata locally with IndexedDB; reopen persisted note, clear visible saving/error state, editable basic export/restore. Do not overwrite previous data.
- Installable manifest/icon and service worker with offline cache of app shell/WASM/CSS. Verify reopening standalone after initial online load/cache.
- Prove handwriting/palm behavior with real Pencil on user's iPad before scaling.

## P1: practical notebooks
- Library: create/open/rename, folders and subfolders, move/duplicate/trash, title search/sort, meaningful empty state. Actual page thumbnails.
- Page add, insert, reorder, duplicate, delete with recovery; stable identity, last page and zoom; vertical multipage navigation with lazy rendering. Page-by-page fallback if continuous edit correctness is not ready.
- Paper templates: blank, ruled, grid/dot, warm/white/dark, portrait/landscape A4/A5; independent ink and paper colors.
- Pen, pencil style, highlighter (single-stroke opacity, overlap behavior), per-tool presets and widths, stroke erase and partial erase once robust, lasso/move/resize where verified, undo/redo consistent with edits.
- Light/dark app chrome; original minimal toolbar, focus mode, page drawer and ergonomic right/left hand option.

## P2: PDF/media
- Import local PDF and images with file input. Preserve original PDF bytes, per-page sizes/crop/rotation; editable ink independent from PDF.
- Export current/range/full notebook PDF; retain original text/vector sources where supported, clearly disclose any flattened/rasterized content. Verify annotation alignment.
- Image insertion with scale/move if robust; keep originals local, no photo permissions beyond file picker. Handle bad/protected PDFs safely; never bypass document restrictions.
- Editable export remains distinct from flattened PDF.

## P3: stable
- Versioned .paperly backup with editable portable strokes/assets, validated restore/import conflict handling, migration-safe PWA updates, non-destructive corruption recovery, periodic backup reminder and clear storage state.
- 200+ page performance test with realistic synthetic notes; bounded caches, responsive UI, cancellation, accessible controls, narrow and portrait/landscape layouts.
- Validate Home Screen installation, offline reload after cold close/reopen, cache update retaining notes, separate-origin/container caveats, Safari physical Pencil.
- No backend required for local use. Native desktop builds and Android PWA support are part of the intended product; optional cross-device sync later after local correctness.

## Non-goals for 1.0
AI, OCR, cloud sign-in, handwriting recognition, collaborative editing, subscriptions, audio recording, analytics, template marketplaces, native app store packaging, native SDK integration, custom PDF parser. No exact proprietary UI clone.

## Markdown and portability (confirmed)
After handwriting MVP, add Markdown documents in same library as notebooks. Native desktop opens/saves existing .md directly (UTF-8, preserve relative links/assets and changes made by other apps; conflict protection). Web imports/exports ordinary .md files, stores drafts in IndexedDB. Simple editor: plain Markdown syntax, cursor/selection, undo/redo, headings, lists, code blocks, math if justified, split/read preview optional, basic keyboard shortcuts and accessible focus. Use a Markdown parser with safe rendering; disable raw HTML/sanitize links, no execution of user text, no external asset network by default. Do not replace a user's Markdown file with a binary format.
The .paperly archive is a versioned typed container for Markdown text and editable vector ink, page/section ordering, assets and PDF source. Initial UI supports separate document kinds, with hybrid reading/editing explicitly deferred. Unsupported mixed content must be preserved or opened read-only/exported, never dropped. Future hybrid support planned structurally, not claimed now. Optional sync after local data integrity, user-controlled and opt-in; avoid mandatory account/backend.
