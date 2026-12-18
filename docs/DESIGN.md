# Original design system and layouts

## Direction
The app should feel as convenient as Notability for writing and navigation but not resemble it pixel-for-pixel. Paperly's identity: understated stationery, warm neutral surfaces, muted evergreen accent, continuous generous paper, a compact **tool shelf**, and a collapsible page drawer. Use accessible open-source icons (e.g. Lucide; pin and honor license), no app screenshots, copied logos, proprietary assets, blue Notability-style branding, or exact recreation of any other app's toolbar. Avoid glass overload, gradients, excessive floating cards, pill-everything, decorative text.

## Design tokens (initial, adjust after device preview)
Light:
- library/workspace backdrop: #F0F1EF
- navigation/toolbar surface: #FCFCFA
- primary text: #202721
- secondary text: #66716A
- divider: #DBDED9
- accent: #356A59 (evergreen)
- selected shelf surface: #E4EEE8
- paper white: #FFFEFA; ruled line #D9E2E0
- destructive: use system red with contrast.
Dark: use GPUI semantic color tokens and prefers-color-scheme with user override; accent #8BC4AA if contrast passes. Paper remains its chosen paper color unless user opts to change it. Keep ink and PDF content unaffected by switching UI theme.
Typography: system-ui font stack, title ~24–28 CSS px library, header 17px medium, body 15–17px, supporting metadata 13–14px; respect browser text sizing/accessibility. Touch controls at least ~44 x 44 CSS px; separators rather than extra labels.
Spacing: base 4px increments, margins 16–24 desktop-ish iPad, 8–12 editor shelf, 8–12 inter-page gap. Corner radius 8–12 for controls/cards. Subtle borders/shadows only where helpful.

## Screen 1 — Library
- Responsive GPUI flex layout split view: leading navigation with All Notes, Recent, Favorites (once implemented), Trash, folders. One clear New Notebook action + import action.
- Main area has heading, search, compact sort/view toggle, grid with genuine first-page thumbnail or simple color cover, title, last-edit date. Long title wraps/truncates sensibly. Context menu: open, rename, move, duplicate, export, trash.
- Empty state with plain "No notebooks yet" and create/import actions. No fake notebooks. Folder and notebook navigation use stable IDs. Sidebar collapses in narrow multitasking.

## Screen 2 — Editor (primary)
Landscape concept (not locked to exact proportions):
```
┌───────────────────────────────────────────────────────────────────┐
│ ‹ Library   Linear Algebra               Saved*    Share    ··· │
├───────────────────────────────────────────────────────────────────┤
│      [Undo Redo]  [Pen Pencil Marker Erase Select]  [● ● ● +]     │
│                   [width 0.5 | 1.2 | 2.0]       [paper]           │
├──────── optional page drawer ─────┬──────────────────────────────┤
│ Page previews and actions         │        generous paper         │
│ [1]                               │     actual editable ink       │
│ [2]                               │                              │
│ [3]                               │       continuous next page    │
│ [+ page]                          │                              │
├───────────────────────────────────┴──────────────────────────────┤
│ [Pages]                Page 2 of 3                    [+ page]  │
└───────────────────────────────────────────────────────────────────┘
```
The save label is actual state; hide 'Saved' when calm if space is scarce. Prefer a compact centered tool shelf that remains independent of the paper; different grouping, spacing and accent than competitor layouts. Thumbnail drawer overlays on narrow widths without shrinking the writing area excessively. Page indicator may live in top bar or bottom unobtrusive status strip; do not duplicate it. Add page action near page navigation, not two identical prominent actions.
- First row: close/back, editable name via menu, undo/redo if toolbar cannot fit, export, menu.
- Tools: primary tools always easily reachable, selection clearly visible beyond color. Secondary tools in popover; tap active tool again to open width/color options. Use a simple custom accessible web toolbar; do not offer two toolbars simultaneously.
- Colors: black or paper-appropriate default, dark navy, red, green and one custom color action. Show current swatch, recent/pinned colors. Remember per-pen width/color; eraser has separate mode.
- During writing, no popups/warnings except real failures. While panning, pencil-only mode leaves fingers for navigation, preserve pinch. Zoom not required to draw. Tool labels on VoiceOver, keyboard focus, accessible names, pointer/help.
- Focus mode collapses drawer and most chrome; show accessible restore control, never trap user.
- Page background content, image objects where supported, editable ink in front. Paper centered with calibrated logical bounds; zoom transforms all layers together.

## Screen 3 — Page drawer
Thumbnail for each actual page; current selection border, page number, insertion via +, context menu (duplicate/reorder/delete/share). Drag-and-drop reorder with equivalent accessible menu controls. Lazy thumbnails, low-memory original resolution generated only on demand. Avoid loading an active canvas per thumbnail.

## Screen 4 — New notebook / paper
Short sheet: name, page size/orientation, template preview, color; one Create action. Reasonable defaults A4 portrait, blank/ruled. No wizard or cover picker required to begin writing. Changing template doesn't move ink. Page resize if allowed must warn about cropping/offer safe transform, never silently clip original.

## Screen 5 — Settings / backup
Grouped semantic HTML forms: input (Pencil-only/finger), appearance, default page, storage/backup, about/version. Exclude login and subscriptions. Include backup/restore and clear confirmation for destructive operations. Use actual status rather than marketing.

## Adaptive checks
Test iPad 11-inch landscape/portrait plus narrow split windows, 100% and zoomed paper, toolbar overflow, left-handed gestures, VoiceOver labels, dark/light chrome with light/dark paper. No overlapping controls, clipped titles, unreachable page insert, extra scroll intercept or unreadable selected color. Capture actual Playwright browser/device screenshots, then inspect for clipping. Do not deliver a static mock as the app.

## GPUI web-specific implementation
- Use GPUI views/entities/actions and flex-style layout for chrome, not an unrelated DOM UI framework. Use a custom GPUI element for writing, with bounded vector stroke/path painting. If GPUI input lacks pen pressure/type, use a narrowly scoped web-sys PointerEvent bridge on the actual drawing surface. Do not inject global handlers or duplicate event delivery. If GPUI ink rendering itself is a blocker, a carefully aligned DOM Canvas 2D overlay is a fallback requiring explicit evidence and recorded tradeoffs, not a second frontend.
- Use accessible GPUI action/focus APIs, stable IDs and readable contrast. GPUI web accessibility capabilities must be verified separately from desktop: test VoiceOver, offer focused semantic DOM controls for critical actions if needed, disclose unavailable accessibility rather than claim it. Use accessible browser file input for imports.
- Browser shell CSS handles full viewport, safe areas/viewport-fit=cover, 100dvh fallback, virtual keyboard, touch-action only where input is owned; never globally disable browser zoom. Feed measured available viewport to GPUI. Test landscape/portrait and split view. A DOM overlay, if used, must not cover controls or drift under zoom/rotation.
- Use shared Rust theme tokens to implement accent, light/dark chrome. Preserve ink/paper independently. Stable geometry and devicePixelRatio never change stored points. Let GPUI schedule draws with bounded refresh; do not rerender all pages on every sample.
- Test approximate iPad CSS viewports 820x1180 and 1180x820, narrow split widths, physical iPad. Capture genuine empty/library/editor/settings screenshots with synthetic fixtures only. No fake save status or inert controls. Use visual/accessibility fixtures only in explicit test modes.
