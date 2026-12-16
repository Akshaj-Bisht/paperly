# Product requirements

## User and goal
Student using an A16 11-inch iPad for handwritten college notes, equations, diagrams, lecture slides and revision. Linux is primary development machine. Wants an uncluttered notebook instead of paying recurring fees for unwanted advanced features. App should be useful even if left permanently offline between signing refreshes.

## P0: version 0.1, smallest valuable slice
- Library opens immediately; create notebook, rename, open, return, delete via confirmation/trash.
- Initially one page; blank or ruled template; fixed logical page coordinates.
- Native Apple Pencil or supported stylus input, pressure/tilt only when hardware exposes it; pencil-only setting and optional finger drawing. Do not assume A16 iPad's specific pencil model supports every feature (USB-C Pencil lacks pressure sensitivity).
- Inking tools: pen, pencil, highlighter, vector/stroke eraser, bitmap eraser where SDK supports it; at least 4 presets, editable color and width per tool; undo/redo using native drawing history.
- Zoom and pan with no accidental drawing during navigation; retain original ink on rotation/resize.
- Local automatic saving; restore after reopening, backgrounding, normal termination. Clearly indicate persistent save errors.
- Basic notebook backup/export of editable source or a documented recoverable export; implement a full validated package by v0.4.

## P1: version 0.2, practical notebook
- Multiple pages; append/insert/duplicate/reorder, delete with confirmation/undo as appropriate, page thumbnails, jump to page, remembered last page and zoom.
- Continuous vertical page navigation is target. Use one page active editor fallback with accessible previous/next until continuous mode is verified. Page virtualization for big notebooks.
- Folder tree, rename/move notebooks, sort by modified/name, title search, optional favorites, trash recovery.
- Paper: blank, ruled, grid, dot; white/warm/dark backgrounds, A4/A5 and landscape/portrait, per-page template. Editable background does not change ink identity.
- Lasso/select/move via PencilKit-supported selection, native undo. Do not promise a selection feature until verified on target SDK.
- Light/dark app chrome; paper appearance independent. Simple focus mode, left/right docking option if useful.

## P2: version 0.3, PDF workflow
- File picker and share export. Import PDF from Files, copy source into app-owned storage, preserve page sizes and orientation, create linked pages.
- Handwriting independent from source PDF; never overwrite original. PDF rendering and ink share coordinate space; export accurate page count, order, crop box, rotation, annotations.
- Insert a photo/image from system PhotosPicker/file picker if it can be edited safely. No broad photo permissions; keep user-provided content local. If supporting move/resize before stable z-order/history is too risky, defer to next milestone with explicit status.
- Export full notebook or selected page range to PDF; original PDF/text stays vector/searchable where achievable, ink may be rasterized at documented resolution; keep editable backup format.
- Read/export protected PDFs only after password entry with normal PDFKit support; show error if unsupported. Never bypass document restrictions.

## P3: stable v1.0
- Editable .paperly archive backup, restore validation, conflict-safe import, trash and undo where feasible, corrupted entry recovery, migration/versioning, file protection appropriate for note availability.
- Long-notebook performance, memory caps, thumbnails, cancellation, error/empty states, accessibility, adaptive landscape/portrait, focus mode.
- Tested updates with the same bundle ID and real on-device data backup before signing changes.
- No-billing dependency on free personal signing workflow; document renewal and backup.

## Non-goals for 1.0
AI, handwriting recognition, OCR, autocomplete, collaboration, audio recording, templates marketplace, subscription, server accounts, remote analytics, Android/iPhone/web client, custom PDF parser, proprietary clone. Optional local/offline shape snapping, iCloud or user-owned sync may be evaluated later but not prerequisites.

## Accessibility and user experience
Visible actual notebook title, page count/current page, pen state, width and color, accessible actions, clear empty state and direct new notebook/create page buttons. Don't show onboarding repeatedly, filler tags, marketing copy, decorative counters, fake success/save statuses or modal interruptions on each stroke.
