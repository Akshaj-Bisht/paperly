# Acceptance and test protocol

Every test record: date, git commit, toolchain/platform/OS, procedure, expected result, observed result, evidence, outcome PASS/FAIL/BLOCKED/NOT RUN. Linux tests, macOS compile, simulator interaction, and real iPad tests are separate columns. Use synthetic notebook fixtures, never private college notes in CI artifacts.

## P0 portable and CI
- Manifest Codable round-trip including stable UUIDs, Unicode titles, folder cycles, page order; reject unsupported schema before overwrite.
- Page geometry finite/positive; correct A4/A5; portrait/landscape; view-to-page coordinate mapping round-trip, PDFs rotations/crop mapping unit tests where possible.
- Atomic storage error injection, out-of-order saves/newer revision wins, distinct pages not overwritten, create/update/delete and failure leaves recoverable data.
- Core Swift package tests portable where toolchain exists. CI validates generated project, tests app on dynamically selected supported simulator, compiles iphoneos arm64 target, verifies IPA zip/root plist/executable/SDK/bundle ID and checksum. No simulator binaries in IPA.
- UI smoke: library EMPTY, create/open/rename, toolbar button selected/disabled state, navigation, editing persistence (finger drawing in simulator if reliable), delete confirmation; no placeholder commands.

## Real iPad — baseline
- Record exact iPadOS and pencil model; install and launch unsigned-artifact-after-personal-signing; no network permission/login.
- Pencil-only: write while palm rests, finger scrolls/zooms and doesn't draw, Pencil strokes begin immediately. Any-input toggle: finger can write where intended. Check device-supported pressure/tilt (USB-C Pencil pressure unsupported; not an app bug).
- Pen/pencil/highlighter change, widths/colors preserved per tool, eraser modes, undo/redo and disabled states; lasso select/move if available; first stroke after tool/page activation captured.
- Write on blank and ruled paper, pan, pinch, rotate, change theme; compare stroke positions to printed template. Back/close/reopen; background and resume; kill only after save indicator, relaunch; test rapid app switching and real save errors if injectable. Airplane Mode note-taking/import local file/export. No claim that unsaved ink survives abrupt kill before write; measure save window.
- 3+ pages: different drawings, rapid switch, reorder, duplicate (new page UUID, independent ink), delete/trash/restore, remember last page. Multi-page scroll and active-canvas handoff: first stroke retained, not writing on wrong page, page scroll smooth.
- Check 11-inch portrait/landscape, narrow split view, toolbar width and menu, focus exit, thumbnail drawer, color contrast, light/dark paper vs UI, VoiceOver controls, touch targets; actual screenshots with synthetic content. Inspect full-size layout and fix overlap.
- SideStore refresh then open existing notebook; update with same bundle ID and version after exporting backup. Verify ink and PDF remain; if app identity changes, document safe restore, do not delete old app until backup validated. Test signing expiry recovery only with expendable fixture data.

## PDF and backup
- Import one normal, one rotated and one mixed page-size PDF with identifiable visual markers; draw over exact markers, zoom/rotate, export, reopen in Files viewer; pages/order/bounds/ink alignment preserved and original source bytes unchanged.
- Page selection/export range only selected pages; duplicate PDF page without modifying original; huge PDF render memory bounded; missing/protected/corrupt source yields clear error.
- Editable archive backup then import into second notebook; source still present, ink remains editable, original assets present; content compare hash/metadata appropriately. Reject traversal, absolute paths, symlinks, zip bombs/oversize counts, duplicate IDs, missing referenced entries, invalid JSON, unsupported newer version. No overwrite on failed import or duplicate.
- Simulate interruption before/after manifest commit; recover last consistent version, distinguish orphaned new asset vs lost referenced file.

## Performance targets (goals, measure, not promises)
Device A16 11-inch, synthetic 200-page ruled notebook with realistic ink/assets. Capture cold launch, time opening notebook, page navigation, sustained writing/scrolling, memory after repeated navigation, thumbnail caching, PDF export time, save latency and background behavior. Initial targets: library usable within ~2s in warm/cold typical use, page switch under ~200ms when cached, smooth input/scroll near display capabilities, save durable within ~1s after stroke pause without blocking UI, bounded canvas/cache memory (no monotonic growth with page count). Use Instruments if available via macOS or on-device metrics and OS observations; record actual numbers or NOT RUN. These are provisional goals, not hard claims. Don't cap the user's notebook page count merely to conceal perf bugs.

## Definition of done
All required tests for the milestone run/pass or explicitly deferred with owner acceptance. No severe data-loss, crash, incorrect ink alignment or broken interaction remains. CI and device evidence are clearly distinguished. No fake statuses or screenshots, no claim of sideloading success without owner confirmation.

## First personal build record

Record the commit, workflow run, checksum result, actual iPadOS version, SideStore version and stylus model. Use only synthetic content. Keep results separate for each input device.

1. Sign and launch. Expect an empty library. Make a ruled notebook and draw a mark through a line with the Amazon Basics stylus. Compare with a finger. Touch drawing is initially enabled. Test palm contact separately. A stylus delivered as touch cannot be distinguished from a finger by this setting.
2. Pan with two fingers, pinch and rotate. Check the mark stays on the same rule. Verify pen, pencil, highlighter, color, width, stroke and pixel erasers, undo and redo. Tap the hand tool to test Pencil-only mode and one-finger pan. Switch back for the third-party stylus if needed.
3. With Airplane Mode on, draw, immediately return to Library, reopen and compare. Draw again, background immediately, resume and compare. After Saved, terminate and reopen. Export to On My iPad and confirm a nonempty JSON file. Rename, move to Trash, restore and reopen. Repeat on blank paper.
4. Separately test actual Apple Pencil handwriting, one-finger navigation and palm rejection when available. Record unavailable hardware as NOT RUN. Do not infer Apple Pencil results from third-party input.
