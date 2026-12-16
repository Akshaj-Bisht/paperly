import SwiftUI

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    @Environment(\.scenePhase) private var phase
    @State private var store: NotebookStore?
    @State private var failed = false

    var body: some View {
        Group {
            if let store {
                LibraryView(store: store)
                    .tint(Color.evergreen)
                    .accentColor(.evergreen)
            } else if failed {
                ContentUnavailableView {
                    Label("Notebook storage unavailable", systemImage: "folder.badge.questionmark")
                } actions: {
                    Button("Retry", action: openLibrary)
                }
            } else {
                ProgressView("Opening Paperly…")
            }
        }
        .task(id: phase) { openLibrary() }
    }

    private func openLibrary() {
        // The playground host prepares the project before its scene is active.
        // Keep the same store across background transitions and preserve dirty ink.
        guard phase == .active, store == nil else { return }
        guard let support = FileManager.default.urls(for: .applicationSupportDirectory,
                                                      in: .userDomainMask).first else {
            failed = true
            return
        }
        store = NotebookStore(root: support.appending(path: "Paperly/Library/notebooks"))
    }
}
