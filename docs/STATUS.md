# Implementation status

2026-12-16 · CachyOS x86_64 · initial Linux validation before publication. The original tree contained specifications only. The owner subsequently authorized the public GitHub repository and Actions. Isolated child checkouts had no base commit, so implementation was sequential.

| Milestone | Code | Linux | macOS CI | Simulator | Actual iPad | State |
|---|---|---|---|---|---|---|
| 0 | XcodeGen, workflow, simulator selection, packaging | Static checks passed | Blocked, no remote | Not run | Not run | Open |
| 1 | One-page writing increment | 6 core tests passed | Blocked | Not run | Not run | Open |
| 2–5 | Not started | Not run | Not run | Not run | Not run | Await gates |

## Implemented, awaiting Apple SDK verification

- project.yml defines a shared Paperly scheme, application, hosted tests and UI tests. The workflow uses macos-15, Xcode 26.3 and checksum-pinned XcodeGen 2.49.1. Device packaging checks the extracted app, plist, arm64 and iOS platform, archive root and SHA-256. No signing material required.
- SwiftUI library, empty state, create/open/rename, confirmed Trash and restore, unreadable-file recovery export. One fixed A4 page, blank or ruled. PencilKit canvas and page-scoped undo, three ink tools with persisted widths, four swatches and custom color, two erasers, input toggle, shared UIKit zoom/pan, save status, retry, flush on navigation and lifecycle events, editable JSON export.
- Owner confirmed me.akshajbisht.paperly and reports possibly iPadOS 27. Minimum target 18.0 remains provisional until actual version and install are verified. Amazon Basics stylus in use, no Apple Pencil currently. Touch drawing defaults on with two-finger pan so a touch-classified stylus has a usable path. Pencil-only mode retains one-finger pan. Stylus classification, pressure and palm rejection are unknown.

## Checks and evidence

All checks below ran on the working tree, with synthetic data. Linux Swift 6.1.2 came from a temporary Swift.org toolchain with local ncurses and libxml2 compatibility libraries. No system packages were changed.

- PASS (exit 0) — `swift test -j 2`, six Swift Testing cases. Unicode and stable IDs survive reopen, rename and Trash. Wrong page and stale revision fail. Injected full-disk errors preserve bytes. Unknown schema, malformed JSON and missing ink stay recoverable. Debounce, bounded delay, overlapping flushes and retry after permission error passed.
- PASS (exit 0) — `swiftc -frontend -parse App/*.swift AppleTests/*.swift UITests/*.swift`. Syntax only. No Apple modules were type-checked.
- PASS (exit 0) — `bash -n` on each shell script, `go run github.com/rhysd/actionlint/cmd/actionlint@v1.7.9 .github/workflows/build.yml`, PyYAML 6.0.3 project references and synthetic simulator inclusion/exclusion checks. Downloaded XcodeGen ZIP matched the SHA-256 in scripts/test-apple.sh. Its iOS preset includes iPhone by default, so every target explicitly sets family 2.
- BLOCKED — no origin, no pushed workflow or authorized hosted run. No XcodeGen execution, xcodebuild result, simulator screenshots, IPA, hash, SideStore install, update, refresh, performance or device evidence. Apple tests cover synthetic native stroke persistence, invalid ink rejection and a library UI flow. All remain unrun.

## Decisions and remaining risk

- Schema 1 embeds native ink in one atomic JSON manifest per notebook. This avoids a multi-file commit window for one page but rewrites the whole file per save. Trash is a reversible timestamp. See ARCHITECTURE.md for format, recovery and the planned migration preserving IDs and originals. No in-app import yet. Export is editable source only. Use disposable fixtures.
- Narrow windows use a horizontal shelf. The library uses a grid with a Trash switch until folders and multi-page navigation. Confirm clipping, VoiceOver, contrast, undo, gestures, drawing alignment and zoom quality on the target device. Background time is finite and abrupt termination before a completed save can lose recent strokes.
- Next, verify the first macOS run. Record the Actions URL, commit, checksum and first install outcome. Follow TESTING.md’s first personal build record. Apple Pencil remains a separate open check. Keep Phase 2 gated.
