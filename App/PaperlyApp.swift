import SwiftUI

extension Color {
    static let workspace = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? .systemGroupedBackground :
            UIColor(red: 240/255, green: 241/255, blue: 239/255, alpha: 1)
    })
    static let surface = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? .secondarySystemBackground :
            UIColor(red: 252/255, green: 252/255, blue: 250/255, alpha: 1)
    })
    static let evergreen = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 139/255, green: 196/255, blue: 170/255, alpha: 1)
            : UIColor(red: 53/255, green: 106/255, blue: 89/255, alpha: 1)
    })
}

@main
struct PaperlyApp: App {
    private let store: NotebookStore = {
        var root = URL.applicationSupportDirectory.appending(path: "Paperly/Library/notebooks")
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-isolatedUITest") {
            root = URL.temporaryDirectory.appending(path: UUID().uuidString)
        }
        #endif
        return NotebookStore(root: root)
    }()

    var body: some Scene {
        WindowGroup {
            LibraryView(store: store).tint(Color.evergreen).accentColor(.evergreen)
        }
    }
}
