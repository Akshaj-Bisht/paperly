# Paperly repository instructions

## Objective
Build a dependable, native iPad handwritten notebook. Priorities: (1) notes must not be lost; (2) handwriting must feel natural; (3) interface stays out of the way; (4) offline note-taking; (5) simple, reproducible development and personal installation.

## Sources of truth
Read docs/PRODUCT.md, DESIGN.md, ARCHITECTURE.md, DELIVERY.md, ROADMAP.md, TESTING.md and STATUS.md. Use appropriate skills under .agents/skills. Treat current Apple SDK documentation and compiler output as authoritative for API availability; never invent APIs. If an implementation decision differs from the specs, record reason, impact, and migration in STATUS.md.

## Non-negotiable
- iPad-only native Swift/SwiftUI plus UIKit/PencilKit. PDFKit and Core Graphics for documents. No Flutter, React Native, WKWebView drawing or custom Metal engine for MVP.
- No mandatory accounts, cloud, ads, subscription, AI, OCR, analytics, telemetry or third-party trackers. Note-taking must work with Airplane Mode on.
- Do not clone Notability or Goodnotes. A familiar workflow is fine; use the original Paperly layout, palette, system symbols and components. No copied assets.
- PencilKit must own stroke capture/rendering. Don't translate every touch event through SwiftUI, draw freehand using a web canvas, or rasterize source ink for storage.
- Preserve stable notebook/page UUIDs and original imported PDFs. Never reset corrupt drawings to empty and overwrite them. Never discard unsaved ink. Never use sample content as a substitute for actual functionality.
- No silent destructive actions. Trash/confirmation for irreversible deletes, recoverable writes, backup/export.
- Personal signing uses a constant bundle ID; no code signing secrets or private user notes in source, CI, logs or artifacts. No special entitlements unless justified and compatible with free signing.
- No publishing, payment, account changes or permanent data deletion without owner authorization.
- Use only the dependencies necessary. Favor Apple frameworks. Pin any added dependency/action version; document license, reason, and maintenance risk.

## Engineering conventions
- Proposed iPadOS deployment floor 18.0; verify owner OS first and SDK compatibility. Build with a pinned, supported Xcode version and macOS runner image; do not assume SDK versions from Linux.
- Proposed bundle ID: me.akshajbisht.paperly; owner may change before the first installed build, then keep it stable. App target family iPad (2). Arm64 device artifact, not simulator.
- Swift 6-compatible design: explicit main-actor UI and canvas, disciplined background I/O, no unchecked Sendable to mask real races. Prefer plain value models, protocol seams, small cohesive modules, native Observation where available.
- File-backed canonical notebook manifests and per-page data. SwiftData, if introduced, is a rebuildable optional index, never a second source of truth.
- All UI actions (tool selection, save, navigation, export) must be wired. Accessible SF Symbols, descriptive VoiceOver labels, >=44pt regular touch targets where feasible, adaptive interface and Dynamic Type in settings/library.
- Keep one main user-facing application, minimize screens, dependencies and feature flags. Use conditional compilation only where needed for portable tests.
- No blanket reformatting unrelated code. Review git status/diff; preserve existing changes; avoid committing generated artifacts, private notes or DerivedData.

## Workflow
1. Inspect repository and STATUS; choose milestone and relevant skills.
2. Implement a vertical slice, source + tests + docs; avoid scaffolding that doesn't compile.
3. Validate on available platforms. On Linux, use portable Swift tests and scripts only; do not report Linux as validating SwiftUI/PencilKit.
4. Run macOS CI if authorized/available; record build ID or exact missing setup. Request real-iPad tests as needed.
5. Review project generation, loading, save race behavior, error states, accessibility, and diff.
6. Record confirmed vs unverified behavior in STATUS. Update docs when interfaces change.
7. Final report: actual results, evidence, limitations, next step.

Do not mark a phase done until its explicit acceptance gate passes. If the user asks for a later feature before a gate, keep the unverified status visible; do not silently claim completion.
