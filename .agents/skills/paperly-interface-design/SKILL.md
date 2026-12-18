---
name: paperly-interface-design
description: Create or revise GPUI notebook library, editor, page drawer, settings, and shared desktop/mobile responsive UI, including focus and accessibility.
---

# Paperly Interface Design

1. Read DESIGN and PRODUCT; original warm neutral/evergreen stationery identity, compact tool shelf, uncluttered page. Familiar workflow, no Notability/Goodnotes exact copies or proprietary icons/artwork.
2. Use actual GPUI Render/views/entities/actions and stable IDs, flex layout, meaningful labels/controls, no decorative text, fake data, inert toolbar or false save status. Make library contain notebook and separate Markdown docs. Preserve writing space and responsive page drawer.
3. Build shared UI, adapt to available viewport and native/web platform differences. Test 11-inch portrait/landscape, Android narrow, Windows/Linux desktop, keyboard/focus/touch, theme independent of paper, save status and error states. Browser shell handles safe areas and touch region; avoid layout intercepting pen.
4. Apply GPUI accessibility actions/labels and verify keyboard/VoiceOver, explicitly document web accessibility gaps and add scoped semantic DOM fallback controls only where needed. Do not infer desktop support applies to browser.
5. Run actual renderer/browser tests; inspect genuine screenshots, fix clipping and overlap. Use synthetic fixtures only and test mode not deployed. No visual-only mock.
6. Coordinate interfaces with drawing/storage; report confirmed interactions and real device limitations.
