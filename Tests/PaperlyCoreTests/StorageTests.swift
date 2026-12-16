import Foundation
import Testing
@testable import PaperlyCore

private func fixture(_ body: (NotebookStore, URL) async throws -> Void) async throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: url) }
    try await body(NotebookStore(root: url), url)
}

@Test func roundTripAndTrash() async throws {
    try await fixture { store, url in
        let first = try await store.create(name: "数学 / 🌿", paper: .ruled)
        let second = try await store.create(name: "Physics", paper: .blank)
        #expect(first.page.width == 595.28 && first.page.height == 841.89)
        #expect(first.page.id != second.page.id)
        let reopened = NotebookStore(root: url)
        #expect(try await reopened.open(first.id) == first)
        try await store.save(first.id, page: first.page.id, replacing: 0, ink: Data([1]))
        try await store.rename(first.id, to: "  Calculus  ")
        try await store.trash(first.id, deleted: true)
        await #expect(throws: StoreError.conflict) {
            try await store.save(first.id, page: first.page.id, replacing: 1, ink: Data([2]))
        }
        try await store.trash(first.id, deleted: false)
        let book = try await reopened.open(first.id)
        #expect(book.name == "Calculus")
        #expect(book.page.ink == Data([1]))
        #expect(book.page.id == first.page.id)
        #expect(book.deletedAt == nil)
        #expect(try await reopened.open(second.id) == second)
        #expect(try await store.list().books.count == 2)
    }
}

@Test func rejectsWrongPageStaleOrInterruptedWrite() async throws {
    try await fixture { store, url in
        let book = try await store.create(name: "A", paper: .blank)
        try await store.save(book.id, page: book.page.id, replacing: 0, ink: Data([5]))
        let before = try await store.original(book.id)
        await #expect(throws: StoreError.conflict) {
            try await store.save(book.id, page: UUID(), replacing: 1, ink: Data([3]))
        }
        await #expect(throws: StoreError.conflict) {
            try await store.save(book.id, page: book.page.id, replacing: 0, ink: Data([4]))
        }
        let full = NotebookStore(root: url) { _, _ in throw CocoaError(.fileWriteOutOfSpace) }
        await #expect(throws: CocoaError.self) {
            try await full.save(book.id, page: book.page.id, replacing: 1, ink: Data([6]))
        }
        #expect(try await store.original(book.id) == before)
    }
}

@Test func unreadableFilesArePreserved() async throws {
    try await fixture { store, root in
        let book = try await store.create(name: "A", paper: .blank)
        let url = root.appendingPathComponent(book.id.uuidString + ".json")
        let original = try await store.original(book.id)
        var future = try #require(JSONSerialization.jsonObject(with: original) as? [String: Any])
        future["schemaVersion"] = 2
        var missing = book
        missing.page.revision = 1
        for bytes in [Data([0]), try JSONSerialization.data(withJSONObject: future), try JSONEncoder().encode(missing)] {
            try bytes.write(to: url)
            #expect(try await store.list().unreadable == [book.id])
            await #expect(throws: (any Error).self) { try await store.rename(book.id, to: "B") }
            #expect(try await store.original(book.id) == bytes)
        }
    }
}
