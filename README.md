# Paperly

Paperly is a local-first handwriting notebook built with **Rust and GPUI**. The current prototype runs in a browser through WebAssembly. You can open a blank or ruled page, write on it, and come back to your strokes after a reload. No account or backend is required.

## Try the prototype

On Linux, install [rustup](https://rustup.rs/) and run these commands from the repository root. The workspace pins Rust and the WebAssembly target.

```sh
cd paperly-web
cargo install trunk --version 0.22.2 --locked
trunk serve --address 127.0.0.1 --port 8080
```

Open [localhost on port 8080](http://127.0.0.1:8080). Draw with a mouse or stylus, change the pen color and width, erase a whole stroke, or undo and redo. Use one finger to pan and two to zoom. **Fit** brings the page back into view.

The development server skips offline caching. See the [build and testing guide](paperly-web/README.md) for release builds and offline tests.

## Keep a copy of your work

Paperly saves editable strokes in the browser’s IndexedDB. Wait for **Saved** before closing the page. Use **Download ink** to keep a JSON backup outside the browser. **Restore as copy** opens a separate page with its own URL, so bookmark it.

Browser storage can be cleared, and Safari and an installed Home Screen app may store data separately. Use test notes while device and recovery checks are still underway.

## From Swift to Rust

Paperly started as an iPad app using SwiftUI and PencilKit. The [original Swift implementation](https://github.com/Akshaj-Bisht/paperly/tree/swift-legacy) remains available. Keep your original notes and backups. The Rust prototype cannot import PencilKit drawings or Swift archives. See the [migration guide](docs/MIGRATION.md).

The new implementation separates the [Rust ink model](paperly-web/crates/paperly-core), [GPUI rendering](paperly-web/crates/paperly-ui), and [browser integration](paperly-web/crates/paperly-web). The plan is to share the ink model and UI across native Linux and Windows apps and an installable web app for iPad and Android.

## Project status

The one-page prototype has passed drawing, save, restore, and offline reload tests in Chromium and WebKit on Linux. Apple Pencil input, offline cold starts on iPad, and Android support still need device testing. Multipage notebooks, plain Markdown editing, and native desktop builds are planned.

[Roadmap](docs/ROADMAP.md) · [Architecture](docs/ARCHITECTURE.md) · [Test results](docs/STATUS.md) · [Device checklist](docs/TESTING.md)
