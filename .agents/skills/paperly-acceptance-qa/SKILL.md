---
name: paperly-acceptance-qa
description: Review a milestone, run test and regression checks, assess performance, verify UI and native functionality, and report blockers with honest evidence before release.
---

# Acceptance and release QA
1. Read docs/TESTING.md, ROADMAP.md and STATUS.md. Identify milestone's mandatory gate and actual evidence required. Enumerate git changes and risky paths.
2. Run portable unit tests where supported; macOS app and device builds plus simulator tests when available. Validate IPA metadata. Record commands/exit codes/logs. Do not infer Pencil or account signing behavior from a simulator.
3. Review save races, page identity, crash recovery, destructive actions, asset bounds, PDF orientation, keyboard/accessibility, theme, responsive layouts, gestures, memory and backup. Use real synthetic content, not fake screenshots. Inspect actual app screenshots individually.
4. Request specific owner-only checks: physical iPad Pencil model + OS; write/save/close/reopen, offline, multi-page transitions, PDF export, refresh/update after backup. Don't claim passed until observed; redact private data.
5. Measure target performance on 200-page synthetic notebook if possible. Record conditions/actual values or NOT RUN; no made-up numbers. Identify severe bugs, prioritize data loss and crash risk, fix or keep gate blocked.
6. Update STATUS.md table and report confirmed features, unresolved failures, tests not run, decisions/deviations, artifact hashes, and the exact next action. Do not mark v1.0 ready based solely on compilation.
