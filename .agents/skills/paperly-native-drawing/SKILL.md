---
name: paperly-native-drawing
description: Implement or review native iPad handwriting, PKCanvasView integration, tools, gesture arbitration, zoom, undo, selection, and multipage canvas lifecycle.
---

# Native drawing implementation
1. Read docs/ARCHITECTURE.md drawing and storage sections, docs/DESIGN.md and relevant tests. Inspect SDK docs and deployment target; do not copy unsupported beta API.
2. Establish a stable EditorSession with page UUID, revision and active tool state. UIKit/PencilKit lives on main actor; bridge through UIViewRepresentable or dedicated controller. Never reassign .drawing on incidental SwiftUI updates.
3. First build one actual canvas with transparent background, fixed logical page coordinates, native inking/eraser tools, pencil-only toggle, native undo/redo and real state. Use native tool picker if necessary, not both picker and custom toolbar. Guard delegate reentry.
4. Choose one scroll/zoom owner; apply the same transform to paper, PDF and ink. Handle pencil vs touch, palm rejection and zooming; pressure/tilt depend on hardware. Do not synthesize pressure when absent.
5. Before page change, snapshot using captured stable ID and revision; await committed save or keep dirty data. Canvas pooling must detach/rebind delegates safely. Never drop first stroke when switching. If continuous page editing cannot reliably work, ship verified page-by-page fallback and document it.
6. Support lasso/move through actual PencilKit APIs/tool picker, not fake controls. Validate undo history is scoped intentionally and causes saving.
7. Run real SDK build and relevant tests; request real-device checks of Pencil, eraser, lasso, zoom, gestures, save. Document unverified checks distinctly. Return changed interfaces and edge cases.
