---
name: paperly-pdf-media
description: Implement PDF import/page rendering, local images, shared transforms and export across web and desktop with original assets preserved.
---

# Paperly Pdf Media

1. Read ARCHITECTURE PDF/media and geometry, TESTING. Web uses pinned local PDF.js/worker via thin JS bridge; native desktop choose separately verified Rust/native library or defer feature rather than pretending browser JS works natively.
2. User file picker only, original bytes stored once under stable asset ID, no upload/network. Validate sizes/page count, handle password using supported API, reject invalid/protected restrictions safely. Cancel stale work, bounded textures/cache.
3. Shared page coordinate transform with crop and rotation, source PDF behind editable vector ink. Images with stable placements; no source overwrite. PDF export preserve vector/text source where achievable, correct page dimensions/order, ink vector overlay or disclosed raster fallback; editable archive separate.
4. Test identifiable markers in mixed-size/rotated PDF, reopen exports, original hash, page ranges, invalid/missing source, large-file memory/cache and offline worker availability. Use synthetic assets.
5. Report what actually preserves fidelity and tested platforms. Do not claim export complete if visual alignment unverified.
