---
name: paperly-ink-engine
description: Implement or review vector handwriting, Apple Pencil browser pointer capture, GPUI custom element rendering, smoothing, gestures, eraser, lasso, zoom and undo.
---

# Paperly Ink Engine

1. Read ARCHITECTURE drawing contract and TESTING; stable UUID/revision, logical page coordinates independent of viewport/DPR. Rust vector samples and command history are canonical, not bitmap.
2. Inspect actual GPUI web event metadata. Use documented GPUI input when sufficient, otherwise narrow web-sys PointerEvent bridge on drawing surface. Track pointerId/type, capture, down/move/up/cancel/lostcapture. Coalesced samples optional with fallback; predicted samples preview only. No double event delivery.
3. Pressure/tilt hardware-dependent, constant width fallback. Pencil-only ignores finger/palm marks, gestures pan/pinch with one owner, explicit optional finger/mouse mode. Avoid global touch suppression, do not promise native palm rejection. Test actual iPad.
4. GPUI custom painting/path API at pinned revision, bounded per-frame redraw, active preview independent of committed strokes, no whole-tree updates per sample. Canvas 2D overlay only if necessary and tested for alignment, z-order and accessibility, same core. Defer custom WebGPU engine.
5. Unit test dots, fast strokes, endpoints, smoothing, width, erase, undo/redo, inverse transforms, highlighter alpha, lasso and page IDs. Bound visible renderer/cache, flush revisioned save before page eviction. Fail safely; do not commit wrong page.
6. Request owner Pencil test and document actual measurements; synthetic pen does not prove hardware. Stop at feasibility gate if unacceptable.
