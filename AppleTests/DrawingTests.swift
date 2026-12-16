import PencilKit
import XCTest
@testable import Paperly

final class DrawingTests: XCTestCase {
    @MainActor
    func testStrokeSurvivesReopenAndToolChanges() async throws {
        let root = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = NotebookStore(root: root)
        let book = try await store.create(name: "Synthetic", paper: .ruled)
        let editor = try EditorSession(book: book, store: store)
        let points = (0...8).map { i in
            PKStrokePoint(location: CGPoint(x: 30 + i * 5, y: 70), timeOffset: Double(i) / 100,
                          size: CGSize(width: 3, height: 3), opacity: 1, force: 1, azimuth: 0, altitude: .pi / 2)
        }
        let stroke = PKStroke(ink: PKInk(.pen, color: .black),
                              path: PKStrokePath(controlPoints: points, creationDate: Date()))
        editor.canvas.drawing = PKDrawing(strokes: [stroke])
        editor.instrument = .pixel
        XCTAssertTrue(editor.canvas.tool is PKEraserTool)
        editor.instrument = .pencil
        XCTAssertTrue(editor.canvas.tool is PKInkingTool)
        let saved = await editor.flush()
        XCTAssertTrue(saved)
        let reopened = try await store.open(book.id)
        let next = try EditorSession(book: reopened, store: store)
        XCTAssertEqual(next.canvas.drawing.strokes.count, 1)
        XCTAssertFalse(next.canUndo)
        XCTAssertEqual(next.autosave.state, .saved)
    }

    @MainActor
    func testInvalidInkBlocksEditing() async throws {
        let root = URL.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = NotebookStore(root: root)
        let book = try await store.create(name: "Synthetic", paper: .blank)
        let bad = Data([0xff, 0x01, 0x00])
        try await store.save(book.id, page: book.page.id, replacing: 0, ink: bad)
        let corrupt = try await store.open(book.id)
        XCTAssertThrowsError(try EditorSession(book: corrupt, store: store))
        let original = try await store.open(book.id)
        XCTAssertEqual(original.page.ink, bad)
    }
}
