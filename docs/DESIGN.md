# Original design system and layouts

## Direction
The app should feel as convenient as Notability for writing and navigation but not resemble it pixel-for-pixel. Paperly's identity: understated stationery, warm neutral surfaces, muted evergreen accent, continuous generous paper, a compact **tool shelf**, and a collapsible page drawer. Use system SF Symbols, no app screenshots, copied logos, proprietary assets, blue Notability-style branding, or exact recreation of any other app's toolbar. Avoid glass overload, gradients, excessive floating cards, pill-everything, decorative text.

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
Dark: use semantic system dynamic backgrounds and primary/secondary labels; accent #8BC4AA if contrast passes. Paper remains its chosen paper color unless user opts to change it. Keep ink and PDF content unaffected by switching UI theme.
Typography: SF system, title ~24–28 pt library, header 17 pt medium, body 15–17 pt, supporting metadata 13–14 pt; use Dynamic Type for library/settings. Touch controls ~44 x 44 pt; separators rather than extra labels.
Spacing: base 4pt increments, margins 16–24 desktop-ish iPad, 8–12 editor shelf, 8–12 inter-page gap. Corner radius 8–12 for controls/cards. Subtle borders/shadows only where helpful.

## Screen 1 — Library
- Native adaptive split view: leading navigation with All Notes, Recent, Favorites (once implemented), Trash, folders. One clear New Notebook action + import action.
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
- Tools: primary tools always easily reachable, selection clearly visible beyond color. Secondary tools in popover; tap active tool again to open width/color options. Native picker acceptable for first prototype, custom shelf later, no two toolbars simultaneously.
- Colors: black or paper-appropriate default, dark navy, red, green and one custom color action. Show current swatch, recent/pinned colors. Remember per-pen width/color; eraser has separate mode.
- During writing, no popups/warnings except real failures. While panning, pencil-only mode leaves fingers for navigation, preserve pinch. Zoom not required to draw. Tool labels on VoiceOver/pointer/help.
- Focus mode collapses drawer and most chrome; show accessible restore control, never trap user.
- Page background content, image objects where supported, editable ink in front. Paper centered with calibrated logical bounds; zoom transforms all layers together.

## Screen 3 — Page drawer
Thumbnail for each actual page; current selection border, page number, insertion via +, context menu (duplicate/reorder/delete/share). Drag-and-drop reorder with equivalent accessible menu controls. Lazy thumbnails, low-memory original resolution generated only on demand. Avoid loading an active canvas per thumbnail.

## Screen 4 — New notebook / paper
Short sheet: name, page size/orientation, template preview, color; one Create action. Reasonable defaults A4 portrait, blank/ruled. No wizard or cover picker required to begin writing. Changing template doesn't move ink. Page resize if allowed must warn about cropping/offer safe transform, never silently clip original.

## Screen 5 — Settings / backup
Grouped native forms: input (Pencil-only/finger), appearance, default page, storage/backup, about/version. Exclude login and subscriptions. Include backup/restore and clear confirmation for destructive operations. Use actual status rather than marketing.

## Adaptive checks
Test iPad 11-inch landscape/portrait plus narrow split windows, 100% and zoomed paper, toolbar overflow, left-handed gestures, VoiceOver labels, dark/light chrome with light/dark paper. No overlapping controls, clipped titles, unreachable page insert, extra scroll intercept or unreadable selected color. Capture actual simulator/device screenshots, then inspect for clipping. Do not deliver a static mock as the app.
