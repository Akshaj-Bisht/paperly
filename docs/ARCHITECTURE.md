# Technical architecture

## Native project
Generate an iPad-only Xcode project from a source-controlled XcodeGen project.yml (or maintain a validated .xcodeproj if there is already one). Pin XcodeGen version if selected. Use a shared scheme Paperly; separate iOS app target and tests; optional Foundation-only Swift package PaperlyCore for portable types, manifest/validation and persistence tests. Do not pull UIKit, PencilKit, SwiftData, PDFKit or Apple-only APIs into Linux test code. Suggested future folders: App, Models, Features/{Library,Editor,PageManager,Settings}, Core/{Drawing,Storage,PDF,Templates}, Components, Resources, Tests. Introduce modules only when beneficial.

Proposed minimum deployment iPadOS 18.0 (confirm on the owner's iPad); target device family 2; support portrait/landscape; stable ID me.akshajbisht.paperly (confirm before first install). Avoid nonessential provisioning entitlements, iCloud, push, background fetch, group containers. Swift concurrency with @MainActor for UIKit/PencilKit; actor/serial work for filesystem I/O. Pass immutable Data/value objects across actors. Do not move PKCanvasView or drawing objects to arbitrary threads; respect SDK isolation rules.

## Models and relationships
Canonical local files, no dual-authoritative storage. Models Codable with explicit schemaVersion:
- Notebook: UUID id, name, optional folderID, createdAt/updatedAt, ordered pageIDs (or ordered page descriptors), favorite, lastPageID, optional cover style, deletedAt.
- Folder: UUID id, optional parentID, name, created/updatedAt; prevent cycles.
- Page: UUID id, width/height in logical points, template {kind, spacing, color}, optional source PDF asset ID + page index + crop/rotation mapping, optional image placements with stable IDs and transforms, ink relative path, last saved revision.
- Asset: stable ID and relative path, media type, size, original filename (display only), optional checksum.
- Library manifest/index: folders and notebook references/ordering, index version. Rebuild notebook rows from canonical manifests after interruption. SwiftData may be added only as a rebuildable search cache; do not synchronize two sources of truth.
- Preferences: UserDefaults or small Codable document for tools, theme, default page, pencil/finger mode; no vital notebook data stored exclusively in preferences.

Logical page points are independent from screen, display scale, zoom, and orientation. A4 portrait ~595.28×841.89 pt; A5 ~419.53×595.28. Clamp validated positive finite dimensions and transforms; reject unsafe sizes. Keep background geometry and ink in the same coordinate system. Changing viewport never mutates strokes.

## Persistence contract
Store in a stable app-owned Application Support/Paperly directory using FileManager:
```
Library/
  folders.json
  notebooks/<notebook-uuid>/
    manifest.json
    pages/<page-uuid>.drawing
    assets/<asset-uuid>.<safe-extension>
    snapshots/                  # optional previous coherent generation
    thumbnails/                # disposable cache
  Trash/
```
Keep original PDF bytes and image assets; PKDrawing serialized via dataRepresentation() and restored via PKDrawing(data:). Never assume PKDrawing byte format is portable beyond supported OS versions. Verify decode errors; a missing new blank page is distinct from missing existing saved content. Use file names from stable IDs, not untrusted titles, no absolute paths.

- Drawing coordinator snapshots on main actor where appropriate; mark dirty with pageID/generation/revision. Debounce (~300–700ms after changes) with bounded flush latency during prolonged writing, serialize writes via actor. Separate per-page pending revisions. Snapshot exactly the active drawing when leaving a page/notebook; wait for a durable save before evicting it, or visibly retain unsaved state.
- Atomic file replacement (Data.write atomic, or temp+replace), and manifest transaction/recovery. Multi-file updates not automatically atomic: order writes for new assets/pages before published manifest; manifest update before trashing old assets; use journal/versioned generation or recovery strategy for crashes between steps. Never delete referenced data until commit/recovery.
- Revision check prevents stale debounce save overwriting a newer drawing or saving to wrong page. Capture stable pageID and data before selection changes. Saving failure retains in-memory dirty state, shows retry/error, and blocks destructive eviction. Never falsely show Saved. Flush during scene phase or navigation; background time limited, no claim of absolute zero loss on abrupt process kill. Test interruption after completed save and rapid changes.
- Track data changes, not just UI states. Undo/redo modifies drawing and triggers saving. Don't assign canvas.drawing in updateUIView on every refresh; only when page ID/data generation intentionally changes. Handle delegate reentry from assignments.
- Error handling: missing/corrupt manifest or drawing is read-only/recovery-required, offer export original bytes if possible, never overwrite with empty. Trash via recoverable move and consistent manifest. Test disk full and file permission failure via mock/injected storage.
- Backups: versioned .paperly ZIP archive with manifest, page data, assets; optional thumbnail cache excluded or disposable. Use a maintained ZIP library only if necessary, pin it; avoid invoking shell on iPad. Export coherent committed snapshot after flushing. Import into staging and validate file paths (no traversal, absolute paths, symlinks), duplicate IDs, total sizes/entry count/compression ratios, checksums where present, schema compatibility and reference counts; no destructive overwrite; duplicate IDs create separate notebook with remapped IDs. Handle unknown newer versions without data loss. Recoverable format must never depend on unavailable server. Test backup restore with ink and PDF. Store private files only; no cloud requirement.

## Drawing layer
Use PKCanvasView with a UIViewRepresentable or dedicated UIKit controller, PKCanvasViewDelegate and stable lifecycle. Apply PKInkingTool, PKEraserTool, PKLassoTool or documented equivalent available on minimum SDK. If a tool requires native picker, use it and document custom shelf limitation rather than pretending selection moves. Keep old delegate references detached, no leaked observers. Use UndoManager appropriate to active page; define page-scoped policy, no accidental cross-page history. Test undo/redo after edits/page switch. Pressure, tilt, hover, squeeze, double-tap only as supported by pencil model and OS; no hardware promise. Pencil-only vs any-input using documented drawingPolicy.

Start with one active canvas, one page, fixed contentSize, transparent canvas on paper. Add controlled zoom with a UIKit scroll container or PKCanvasView scroll behavior, not competing nested same-axis scroll views. Choose one owner for pan/zoom, apply same transform to template, PDF and ink, clamp viewport. Don't recreate on every stroke; state sends tool changes, page changes, committed revision only. Continuous multi-page plan: outer virtualized collection/scroll viewport, single active editable canvas or tightly bounded visible canvas pool, inactive pages cached previews, switch on touch/selection respecting persistence, ensure first stroke after activation isn't lost. If reliable first-touch handling or gesture handoff is not ready, use explicit page-activation/page-by-page mode rather than fake continuous edit. Stress test 200 pages. Reuse canvases only after snapshot & detach delegate, purge after memory warnings, keep thumbnails sized to display rather than full PDF DPI.

## Rendering/exports
Implement pure paper drawing using Core Graphics or SwiftUI Canvas for background only. Define shared page coordinate conversion used for on-screen and export. PDFKit reads source, preserve pages/crop box, rotation and aspect ratio; store original asset once. Either a page renderer behind canvas or PDFView overlay provider after validating interactions; avoid each page retaining large rendered image at full res. Use CGContext/UIGraphicsPDFRenderer where appropriate. PDF export: original source PDF artwork/text drawn vector where possible, template backgrounds, placed images, ink via bounded PKDrawing image rendering at documented scale; if not preserving vector/searchable source, disclose. Crop to page rectangle, verify transform (PDF y-up vs UIKit y-down), rotate consistently, preserve order and page dimensions. Avoid passing UI objects to background if unsafe, cancel export and report failure. Photos via PhotosPicker / fileImporter, copy security-scoped files while access active then close. Export with system document picker/share sheet; never log private contents.

## Testing seams
Repository protocol/actor, serial writer with injectable failures, portable manifest/geometry package, explicit EditorSession and per-page revision, thumbnail cache with bounded cost. App UI uses feature models for commands/state rather than putting disk I/O in View.body. Tests prove stable IDs, page order, safe imports, round trips, snapshot scheduling, update/restore and PDF bounds. On-device interaction gates are separate from compilation and tests.

## Version 0.1 on-disk and export contract

For this single-page increment each notebook is one atomic JSON file under Application Support/Paperly/Library/notebooks/<UUID>.json. A file is the complete manifest, including its sole page. Its schemaVersion is 1. IDs are UUID strings. Dates use Foundation JSONEncoder’s default seconds since 2001-01-01 UTC. Optional deletedAt marks recoverable Trash. Page width and height are 595.28 and 841.89 logical points, paper is Blank or Ruled and revision is the number of committed drawing changes. At revision zero ink is absent. Otherwise ink is base64 of PKDrawing.dataRepresentation(), including after erasing all strokes. A decoder must validate the notebook and decode ink through PKDrawing(data:) on a compatible Apple OS before editing. A failure means preserve the original bytes.

The share button flushes and exports that same JSON to Files. To recover editable ink programmatically, decode Notebook with JSONDecoder, call validate(), then decode page.ink using PKDrawing(data:) if present. The Apple tests exercise this representation. There is no in-app restore or ZIP support yet. Keep the original installation. Do not rely on a backup until restoration is tested.

The store actor reloads the current file and compares page ID and committed revision before replacement. The editor tracks an independent dirty generation and coalesces concurrent flush requests. It samples on the main actor after 450 ms idle or a 3 s deadline and on exit or scene deactivation. Pending writes and OS background budgets can extend or interrupt this window. A failed write preserves dirty state and blocks exit. The library retains summaries only, though indexing still reads each file. Before multi-page support, stage separate page files under the same stable IDs, validate their contents, publish the new manifest atomically and retain the schema 1 original through migration verification.
