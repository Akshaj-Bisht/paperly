# Implementation status

2026-12-16 · CachyOS x86_64 · initial Linux validation before publication. The original tree contained specifications only. The owner subsequently authorized the public GitHub repository and Actions. Isolated child checkouts had no base commit, so implementation was sequential.

| Milestone | Code | Linux | macOS CI | Simulator | Actual iPad | State |
|---|---|---|---|---|---|---|
| 0 | XcodeGen, workflow, simulator selection, packaging | Static checks passed | IPA validated | Launched | Not run | Open |
| 1 | One-page writing increment | 6 core tests passed | 6 core tests passed | 3 tests passed | Not run | Open |
| 2–5 | Not started | Not run | Not run | Not run | Not run | Await gates |

## Implemented, awaiting physical iPad verification

- project.yml defines a shared Paperly scheme, application, hosted tests and UI tests. The workflow uses macos-15, Xcode 26.3 and checksum-pinned XcodeGen 2.49.1. Device packaging checks the extracted app, plist, arm64 and iOS platform, archive root and SHA-256. No signing material required.
- SwiftUI library, empty state, create/open/rename, confirmed Trash and restore, unreadable-file recovery export. One fixed A4 page, blank or ruled. PencilKit canvas and page-scoped undo, three ink tools with persisted widths, four swatches and custom color, two erasers, input toggle, shared UIKit zoom/pan, save status, retry, flush on navigation and lifecycle events, editable JSON export.
- Owner confirmed me.akshajbisht.paperly and reports possibly iPadOS 27. Minimum target 18.0 remains provisional until actual version and install are verified. Amazon Basics stylus in use, no Apple Pencil currently. Touch drawing defaults on with two-finger pan so a touch-classified stylus has a usable path. Pencil-only mode retains one-finger pan. Stylus classification, pressure and palm rejection are unknown.

## Checks and evidence

Checks used synthetic data. Linux Swift 6.1.2 came from a temporary Swift.org toolchain with local ncurses and libxml2 compatibility libraries. No system packages were changed.

- PASS (exit 0) — `swift test -j 2`, six Swift Testing cases. Unicode and stable IDs survive reopen, rename and Trash. Wrong page and stale revision fail. Injected full-disk errors preserve bytes. Unknown schema, malformed JSON and missing ink stay recoverable. Debounce, bounded delay, overlapping flushes and retry after permission error passed.
- PASS (exit 0) — `swiftc -frontend -parse App/*.swift AppleTests/*.swift UITests/*.swift`. Syntax only. No Apple modules were type-checked.
- PASS (exit 0) — `bash -n` on each shell script, `go run github.com/rhysd/actionlint/cmd/actionlint@v1.7.9 .github/workflows/build.yml`, PyYAML 6.0.3 project references and synthetic simulator inclusion/exclusion checks. Downloaded XcodeGen ZIP matched the SHA-256 in scripts/generate.sh. Its iOS preset includes iPhone by default, so every target explicitly sets family 2.

## Public macOS build · 2026-12-16

[Run 3](https://github.com/Akshaj-Bisht/paperly/actions/runs/49817669217) passed on commit `c2cce858002fcb7b57b8dafbda1e0e0ad8ae1cde`. Run 1 saw only simulator placeholders, so discovery now uses simctl and boots the selected device. Run 2 caught ambiguous CGFloat formatting, fixed with an explicit Double conversion.

- PASS — Xcode 26.3 (17C529), SDK 26.2, six portable tests, shared scheme generation and unsigned arm64 Release build for iPadOS 18.0 and newer.
- PASS — iPad (A16) simulator 26.2, two PencilKit tests (native stroke save/reopen and corrupt drawing refusal) and one UI test (create, select tool, rename, reopen, Trash and restore).
- PASS — [Paperly-unsigned-3](https://github.com/Akshaj-Bisht/paperly/actions/runs/49817669217/artifacts/17010700641) downloaded and rechecked with `sha256sum -c SHA256SUMS` and `unzip -t Paperly-unsigned.ipa`. IPA SHA-256 is `e44f7d41a3b7164cb3940a4697d189e998a188e4ef67d1a8de7ee3808ede1537`. Artifact expires 2027-03-16.
- NOT RUN — personal signing, real launch, stylus input, offline lifecycle checks, refresh, update, screenshot review and performance measurements.

## Decisions and remaining risk

- Schema 1 embeds native ink in one atomic JSON manifest per notebook. This avoids a multi-file commit window for one page but rewrites the whole file per save. Trash is a reversible timestamp. See ARCHITECTURE.md for format, recovery and the planned migration preserving IDs and originals. No in-app import yet. Export is editable source only. Use disposable fixtures.
- Narrow windows use a horizontal shelf. The library uses a grid with a Trash switch until folders and multi-page navigation. Confirm clipping, VoiceOver, contrast, undo, gestures, drawing alignment and zoom quality on the target device. Background time is finite and abrupt termination before a completed save can lose recent strokes.
- Next, personally sign build 3 with SideStore and record the install outcome. Follow TESTING.md’s first personal build record. Apple Pencil remains a separate open check. Keep Phase 2 gated.

## Optional Swift Playground setup

The on-demand Swift Playground workflow builds a copy of Paperly.swiftpm using the same app and storage sources. The Linux ZIP integrity check passed. Opening, running and retaining ink in Swift Playground on a physical iPad require device verification. This source package does not replace the standalone installation gate.

2026-12-16 · [Playground run 49825883014](https://github.com/Akshaj-Bisht/paperly/actions/runs/49825883014) at 9a0f990 passed the Xcode 26.3 generic iOS build. All eight files in the downloaded artifact matched the local ZIP byte for byte. Swift Playground execution on iPad remains unverified.

Physical iPad report — BLOCKED during prewarm. The screenshot shows permission denied for Documents/CurrentUser.txt. A new App playground runs on the same device. Paperly has no references to this file and stores notebook JSON in Application Support. The exact cause is unconfirmed. The optional Paperly.swift import uses the new playground's own project settings and entry point. Treat this as a separate data container. Keep the original intact. No physical launch, save or reopen pass recorded.

[Run 49831967290](https://github.com/Akshaj-Bisht/paperly/actions/runs/49831967290) at 12a6858 passed both generic iOS builds, including Paperly.swift hosted by a fresh MyApp entry point. The [single Swift file](https://github.com/Akshaj-Bisht/paperly/releases/download/playground-0.1.0/Paperly.swift) matched the local source after anonymous download. Device prewarm and persistence still need testing.

Playground 0.1.1 — the project now opens as PaperlyNotes.swiftpm with a dedicated, stable playground ID (me.akshajbisht.paperly.playground). The installed app retains me.akshajbisht.paperly. The original ZIP relied on an implicit parent directory and shared the standalone app identifier. The new archive explicitly includes a writable package directory and writable sources. Its own MyApp entry point waits for an active scene before resolving Application Support or opening the library. These changes isolate project startup. They cannot grant the Swift Playground host permission to write CurrentUser.txt. The host's cause is unconfirmed. Preserve older projects because the new project may have separate storage and does not migrate notes.

2026-12-16 · [Playground run 49834280239](https://github.com/Akshaj-Bisht/paperly/actions/runs/49834280239) at 0b3cc30 passed Xcode 26.3 generic device builds and installed and launched the packaged app on an iPad (A16) simulator. The library directory appeared after activation. This tests the compiled app outside the iPad Swift Playground host. Physical prewarm remains unverified. Extracted sources matched the CI artifact. The anonymous [0.1.1 download](https://github.com/Akshaj-Bisht/paperly/releases/download/playground-0.1.1/PaperlyNotes-0.1.1.zip) matched the local archive, SHA-256 4be070cafdf1772aea21c4cdb05f5c3dd7321885252d330b0ee5828066016958.

0.1.1 device feedback — the CurrentUser.txt error no longer appears, but the owner reports a black screen. The directory check from the previous simulator run did not establish that the user could see the library. Version 0.1.2 removes the active-scene prerequisite, builds the library as the first view, and retains the same project name, playground ID and storage path. Only the library's appearance initiates disk I/O. Two fixed console messages distinguish app initialization from SwiftUI library appearance without recording any notes. Device cause remains unconfirmed.

Correction to 0.1.1 device report — on another launch the same Documents/CurrentUser.txt prewarm failure returned with an empty console on iPad A16, iPadOS 27.2.1. The earlier black screen did not establish a fix. Paperly has no references to CurrentUser.txt. A host startup problem is plausible but unconfirmed.

0.1.2 diagnostic build · [Run 49844327030](https://github.com/Akshaj-Bisht/paperly/actions/runs/49844327030) at 3544648 passed the Xcode builds and iPad simulator library check. Reviewed both simulator screenshots, showing Notebooks, No notebooks yet and Create notebook in light and dark appearances. The extracted source matched the CI artifact and the anonymous [0.1.2 ZIP](https://github.com/Akshaj-Bisht/paperly/releases/download/playground-0.1.2/PaperlyNotes-0.1.2.zip) matched the local file. Running inside Swift Playground on iPadOS 27.2.1 remains unverified. Next check the console for “app started” and “library appeared” before any failure. Preserve existing projects and app data.
