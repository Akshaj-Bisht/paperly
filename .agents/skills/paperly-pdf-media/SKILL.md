---
name: paperly-pdf-media
description: Implement or review PDFKit document import, file picker, PDF overlay/rendering, image placements, shared page geometry and page-range PDF export.
---

# PDF and media workflow
1. Read docs/ARCHITECTURE.md rendering, persistence and geometry. Inspect Apple PDFKit/Core Graphics docs and actual SDK. Do not overwrite PDF source or bind ink identity to viewport.
2. Use system importer/PhotosPicker; copy security-scoped content during authorized access then release access. Store original asset once under UUID, maintain page index and crop/rotation data. Handle bad/password-protected/oversized documents with meaningful errors.
3. Normalize page coordinates shared by background, placements, PencilKit, thumbnails and export. Account for page sizes, crop/media box, rotation and UIKit/PDF origins. Render bounded preview tiles/images; no full document at max resolution. Cancel large tasks safely.
4. Keep source PDF separate from native editable strokes. For export, use original vector source when achievable and render ink with documented bounded scale, correct orientation and no clipping. If source flattened or ink rasterized, document limitation; keep editable backup independently.
5. Test identifiable markers on rotated and mixed-size source PDF and export, reopened PDF page counts/order/dimensions, page ranges, original bytes unchanged, missing/corrupt source and file scope. Use synthetic PDF fixtures.
6. Do not claim text searchability/vector fidelity without inspecting result. Return proof and device-only actions.
