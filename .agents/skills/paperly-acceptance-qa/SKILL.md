---
name: paperly-acceptance-qa
description: Review milestones, cross-platform tests, physical Apple Pencil, browser offline storage, Markdown and data integrity; report actual evidence and blockers.
---

# Paperly Acceptance Qa

1. Read TESTING, ROADMAP, STATUS and relevant skills. Identify explicit gate; source changes and risks, no fake build/test claims.
2. Run portable Rust tests and real wasm/Trunk build, supported GPUI tests, native Linux/Windows checks when available and browser Chromium/WebKit Playwright. Capture real screenshots and inspect every intended layout. Browser emulation is not physical Safari or GPU/pen proof; record blocked GPU environments.
3. Review pointer capture, palm/pressure fallback, page transforms, revision transactions, save errors, archive validation, external .md edits, PDF alignment, cache updates and safe external backup. Use synthetic fixture notes only.
4. Request specific actual owner iPad tests (Pencil model, Safari and Home Screen, resting palm, two-finger gestures, save/cold reopen and airplane mode), Android PWA checks; verify Linux HD4000 and Windows launch separately. Don't claim native mobile distribution.
5. Measure 200-page goals, actual latency/memory/cache trends and user comfort; not guaranteed 120fps. Prioritize ink/data corruption and offline failures above visual polish.
6. Update STATUS with commands/exits, screenshots, platform results, deviations and next action. Keep gate blocked if required physical test unavailable. No stable release with severe data risk.
