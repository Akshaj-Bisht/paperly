# Delivery milestones and agent coordination

Implement in order. Timeline depends on actual CI/iPad access. A gate marked "device unverified" is not passed; other nonblocked work can continue with explicit status, but do not call stable.

| Milestone | Output | Gate |
|---|---|---|
| 0 — Build proof | App shell, real Xcode project, macOS CI, device IPA artifact/hash, owner install instructions | macOS device build succeeds, archive validated, owner's actual IPA installs/launches via SideStore |
| 1 — Writing MVP | One-page notebook/library, native tools, zoom/pan, saves, reopen, elementary editable export/backup | Real Pencil input, controls, persisted ink (reopen/background/Airplane Mode), save failure tests |
| 2 — Notebook | Page flows, thumbnails, folder library, templates, useful page navigation, lasso, continuous scrolling if verified | Multiple pages distinct and save safely; rapid switch/reorder/delete, 200-page load baseline |
| 3 — PDF | Import/export, independent editable ink, aligned PDF background, selected range, image support if stable | Actual Files import/export, rotated/mixed-size PDF and annotation alignment; no source modification |
| 4 — Reliability | Archive schema and safe importer, backups, recovery, trash, migrations, atomic operations | Round trip including PDF + ink, invalid archives and interrupted writes tested |
| 5 — Stable | Polished responsive UI, accessibility, performance, refresh/update, docs | Owner on-device acceptance checklist, actual CI evidence, backup/update validated; honest limitations |

## Teams / task ownership (optional)
Only delegate if the coding agent supports it and the user authorizes parallel tasks. Otherwise the same lead does all roles sequentially. Use distinct worktrees/branches, not simultaneous edits to same files. Lead owns interfaces and integration, resolves conflicts.
- Lead/architecture: project setup, domain types/contracts, milestone tracking, integration. Own App/Models and project.yml initially; agree protocols before parallel work.
- Drawing engineer: Core/Drawing and Editor canvas bridge, gestures, tools, undo. Own only specified paths; coordinate tool state API with UI.
- UI engineer: Features/Library, Editor chrome, PageManager, Settings, Components. Use design spec, actual state, accessibility. Don't duplicate or mock storage/engine interfaces for production.
- Storage engineer: Core/Storage, manifest schemas, repository protocol, backup/migration, unit tests. No destructive changes or private data logging.
- PDF engineer: Core/PDF and PDF-related UI agreed with lead; shared coordinate model, asset integration, export tests.
- Build/QA engineer: CI, scripts, tests/device instructions, evidence. No secret provisioning or repo publication. Review app behavior independently of author.

At each milestone, lead assigns concrete file ownership and API contract, agents return diffs/test evidence/blockers, lead merges after review. If concurrent edits conflict, stop and reconcile with lead before overwriting. Avoid "one agent for everything" monolithic first PR. No generated fake screenshot or duplicate application targets. Follow interface and change-management rules in AGENTS.md.

## Suggested follow-up tasks
After the first prompt is complete:
1. "Implement milestone 2 using the notebook and drawing skills. Make page transitions lossless and use the specified design. Do not proceed to PDF until multi-page tests pass or remain explicitly blocked."
2. "Implement milestone 3 using the PDF and storage skills. Include a mixed-size/rotated PDF test and an exported annotation alignment screenshot or measured comparison."
3. "Implement milestone 4 using the storage skill, run adversarial import and save interruption tests, and verify restores do not overwrite existing notebooks."
4. "Run milestone 5 using UI and QA skills. Fix actual layout and interaction defects. Record on-device results separately from simulated tests. Prepare unsigned artifact only."
