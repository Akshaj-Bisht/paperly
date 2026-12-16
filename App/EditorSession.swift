import PencilKit
import SwiftUI

enum Instrument: String, CaseIterable {
    case pen = "Pen", pencil = "Pencil", marker = "Highlighter"
    case stroke = "Stroke eraser", pixel = "Pixel eraser"

    var symbol: String {
        switch self {
        case .pen: "pen.tip"
        case .pencil: "pencil"
        case .marker: "highlighter"
        case .stroke: "eraser"
        case .pixel: "eraser.fill"
        }
    }

    var ink: PKInkingTool.InkType? {
        switch self {
        case .pen: .pen
        case .pencil: .pencil
        case .marker: .marker
        default: nil
        }
    }
}

struct InkStyle: Codable {
    var width: CGFloat
    var red: CGFloat
    var green: CGFloat
    var blue: CGFloat
    var color: UIColor { UIColor(red: red, green: green, blue: blue, alpha: 1) }

    mutating func apply(_ value: UIColor) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
        if value.getRed(&r, green: &g, blue: &b, alpha: nil) {
            (red, green, blue) = (r, g, b)
        }
    }
}

@MainActor
final class EditorSession: NSObject, ObservableObject, PKCanvasViewDelegate {
    let book: Notebook
    let canvas: PageCanvas
    let autosave: Autosave
    private var observed: PKDrawing
    @Published private(set) var canUndo = false
    @Published private(set) var canRedo = false
    @Published var finger = (UserDefaults.standard.object(forKey: "finger") as? Bool) ?? true {
        didSet {
            UserDefaults.standard.set(finger, forKey: "finger")
            canvas.drawingPolicy = finger ? .anyInput : .pencilOnly
        }
    }
    @Published var instrument = Instrument.pen { didSet { configure() } }
    @Published private var styles: [String: InkStyle] = [:]

    var style: InkStyle {
        get {
            let marker = instrument == .marker
            return styles[instrument.rawValue] ?? InkStyle(
                width: instrument.ink?.defaultWidth ?? 1,
                red: marker ? 1 : 0.10, green: marker ? 0.83 : 0.13, blue: marker ? 0.20 : 0.12
            )
        }
        set {
            styles[instrument.rawValue] = newValue
            UserDefaults.standard.set(try? JSONEncoder().encode(styles), forKey: "inks")
            configure()
        }
    }

    init(book: Notebook, store: NotebookStore) throws {
        let canvas = PageCanvas(frame: .zero)
        let drawing = try book.page.ink.map { try PKDrawing(data: $0) } ?? PKDrawing()
        self.book = book
        self.canvas = canvas
        observed = drawing
        autosave = Autosave(revision: book.page.revision, snapshot: {
            canvas.drawing.dataRepresentation()
        }, persist: { revision, data in
            try await store.save(book.id, page: book.page.id, replacing: revision, ink: data)
        })
        super.init()
        if let data = UserDefaults.standard.data(forKey: "inks"),
           let saved = try? JSONDecoder().decode([String: InkStyle].self, from: data) {
            styles = saved
        }
        canvas.drawing = drawing
        canvas.undoManager?.removeAllActions()
        canvas.drawingPolicy = finger ? .anyInput : .pencilOnly
        configure()
        canvas.delegate = self
    }

    private func configure() {
        if let ink = instrument.ink {
            let range = ink.validWidthRange
            let width = min(range.upperBound, max(range.lowerBound, style.width))
            canvas.tool = PKInkingTool(ink, color: style.color, width: width)
        } else {
            canvas.tool = PKEraserTool(instrument == .stroke ? .vector : .bitmap)
        }
    }

    func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
        synchronize()
        Task { @MainActor [weak self] in self?.refreshHistory() }
    }

    func synchronize() {
        let current = canvas.drawing
        if current != observed {
            observed = current
            autosave.changed()
        }
    }

    func history(redo: Bool) {
        if redo { canvas.undoManager?.redo() } else { canvas.undoManager?.undo() }
        synchronize()
        refreshHistory()
    }

    private func refreshHistory() {
        canUndo = canvas.undoManager?.canUndo == true
        canRedo = canvas.undoManager?.canRedo == true
    }

    func flush() async -> Bool {
        repeat {
            synchronize()
            guard await autosave.flush() else { return false }
        } while observed != canvas.drawing
        return true
    }

    private var backgroundTask = UIBackgroundTaskIdentifier.invalid

    private func endSaveTime() {
        guard backgroundTask != .invalid else { return }
        let token = backgroundTask
        backgroundTask = .invalid
        UIApplication.shared.endBackgroundTask(token)
    }

    func suspend() {
        synchronize()
        if backgroundTask == .invalid {
            backgroundTask = UIApplication.shared.beginBackgroundTask(withName: "Save notebook") { [weak self] in
                self?.endSaveTime()
            }
        }
        Task {
            _ = await flush()
            endSaveTime()
        }
    }
}
