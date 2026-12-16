import SwiftUI

struct ContentView: View {
    // Resolve a path only. LibraryView loads files after it appears.
    @State private var store = ContentView.makeStore()

    private static func makeStore() -> NotebookStore? {
        guard let support = FileManager.default.urls(for: .applicationSupportDirectory,
                                                      in: .userDomainMask).first else {
            return nil
        }
        return NotebookStore(root: support.appending(path: "Paperly/Library/notebooks"))
    }

    var body: some View {
        ZStack {
            Color.workspace.ignoresSafeArea()
            if let store {
                LibraryView(store: store)
                    .tint(Color.evergreen)
                    .accentColor(.evergreen)
                    .onAppear { print("Paperly 0.1.2: library appeared") }
            } else {
                ContentUnavailableView {
                    Label("Notebook storage unavailable", systemImage: "folder.badge.questionmark")
                } actions: {
                    Button("Retry") { store = Self.makeStore() }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
