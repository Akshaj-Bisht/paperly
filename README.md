# Paperly

An offline iPad notebook built with SwiftUI, UIKit and PencilKit. The first increment covers a library and a single A4 sheet per notebook. **Personal installation and real handwriting are unverified.** See [status](docs/STATUS.md) for test evidence.

- Run `swift test` with Swift 6 for the Foundation storage and autosave tests.
- On the pinned Mac runner, `bash scripts/generate.sh` runs core tests and generates the project. Run `bash scripts/package.sh` to build and verify the unsigned IPA, then `bash scripts/test-apple.sh` for simulator tests.
- See [delivery](docs/DELIVERY.md) for the GitHub Actions and SideStore procedure. No app signing secrets belong here.
- Touch drawing starts enabled for a third-party stylus. Pan with two fingers and pinch to zoom. The hand button switches to Pencil-only input with one-finger panning. Tap the current ink tool again to edit width and color.
- The share button exports the current notebook as editable JSON. There is no in-app import yet. Use synthetic notes until save, recovery and updates have been validated on the iPad.

[Product](docs/PRODUCT.md) · [Design](docs/DESIGN.md) · [Architecture](docs/ARCHITECTURE.md) · [Roadmap](docs/ROADMAP.md) · [Test protocol](docs/TESTING.md)

## Swift Playground on iPad

Use Swift Playground 4.7 or later for Swift 6. Download **Paperly-Playground** from a successful [Swift Playground run](https://github.com/Akshaj-Bisht/paperly/actions/workflows/playground.yml) while signed into GitHub. Alternatively, run `python3 scripts/playground.py` on Linux and transfer `build/Paperly-Playground.zip` to Files. Tap the ZIP once, open PaperlyNotes.swiftpm in Swift Playground and press Run. No code pasting or IPA installation is involved. Test with disposable notes and check persistence after closing the project and reopening it. Do not assume the installed app and the playground share data.

If the downloaded project fails during prewarm but a new App playground runs, use the single-file import. Run `python3 scripts/playground.py` to generate `build/Paperly.swift`. In a fresh App playground, use the sidebar’s **+ → Insert from** to add Paperly.swift. In MyApp.swift change only `ContentView()` inside WindowGroup to `PaperlyRoot()` and run. Keep the original project and its data. Test with disposable notes.
