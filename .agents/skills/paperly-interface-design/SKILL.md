---
name: paperly-interface-design
description: Create, refine, or review SwiftUI notebook library, editor tool shelf, adaptive thumbnails, paper selection, settings, original visual identity and accessibility.
---

# Original interface design
1. Read docs/DESIGN.md and PRODUCT.md; inspect live source/screens if available. Implement Paperly identity (warm neutral, evergreen accent, compact tool shelf, collapsible page drawer) and simple writing-first workflow. Do not recreate Notability/Goodnotes interface, artwork, icons, app name or exact palette/layout.
2. Give paper the main screen space. Use native SwiftUI navigation and adaptive split views, real thumbnails, relevant names/dates, SF Symbols, 44pt controls, Dynamic Type and accessible labels. Do not add marketing text, fake badges, sample notebooks, repeated controls, unnecessary cards or glass effects.
3. Build functional views using actual repository/editor bindings. No inert toolbar, static markup, hardcoded content, fake save badge or placeholder share. Handle empty, loading, failure and disabled states. Selection shown through shape/border as well as color.
4. Support iPad 11-inch portrait/landscape, multitasking narrow width, toolbar overflow, focus escape, retained page selection and separate paper/chrome theme. Allow left-handed positioning if implemented. Never let overlays steal Pencil input.
5. Preview actual app on simulator or device, inspect screenshots at actual size, fix overlaps and inaccessible controls, not just appealing mockup. Use synthetic notes; no user content in screenshots/CI.
6. Report screenshots or lack of them, interactions verified, device-only gaps; coordinate state interfaces with drawing/storage leads.
