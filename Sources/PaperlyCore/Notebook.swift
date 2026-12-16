import Foundation

enum Paper: String, Codable, CaseIterable, Sendable {
    case blank = "Blank", ruled = "Ruled"
}

struct Notebook: Identifiable, Codable, Equatable, Sendable {
    let schemaVersion: Int
    let id: UUID
    var name: String
    let createdAt: Date
    var updatedAt: Date
    var deletedAt: Date?
    var page: Page

    struct Page: Codable, Equatable, Sendable {
        let id: UUID
        let paper: Paper
        let width: Double
        let height: Double
        var revision: Int
        // Nil is valid only before the first stroke. An erased drawing has native bytes.
        var ink: Data?
    }

    init(name: String, paper: Paper) {
        schemaVersion = 1
        id = UUID()
        self.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        createdAt = Date()
        updatedAt = createdAt
        page = Page(id: UUID(), paper: paper, width: 595.28, height: 841.89, revision: 0)
    }

    func validate() throws {
        guard schemaVersion == 1, !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              page.width == 595.28, page.height == 841.89,
              page.revision >= 0, page.revision < Int.max,
              page.revision == 0 ? page.ink == nil : page.ink?.isEmpty == false
        else { throw StoreError.invalid }
    }
}

enum StoreError: Error { case invalid, conflict }

struct NotebookSummary: Identifiable, Sendable {
    let id: UUID
    let name: String
    let paper: Paper
    let updatedAt: Date
    let deletedAt: Date?

    init(_ book: Notebook) {
        id = book.id
        name = book.name
        paper = book.page.paper
        updatedAt = book.updatedAt
        deletedAt = book.deletedAt
    }
}

struct LibraryIndex: Sendable {
    var books: [NotebookSummary] = []
    var unreadable: [UUID] = []
}

actor NotebookStore {
    typealias Writer = @Sendable (Data, URL) throws -> Void
    private let root: URL
    private let write: Writer

    init(root: URL, write: @escaping Writer = { try $0.write(to: $1, options: .atomic) }) {
        self.root = root
        self.write = write
    }

    private func file(_ id: UUID) -> URL {
        root.appendingPathComponent(id.uuidString + ".json")
    }

    func original(_ id: UUID) throws -> Data {
        try Data(contentsOf: file(id))
    }

    func open(_ id: UUID) throws -> Notebook {
        let book = try JSONDecoder().decode(Notebook.self, from: original(id))
        try book.validate()
        guard book.id == id else { throw StoreError.invalid }
        return book
    }

    func list() throws -> LibraryIndex {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        var result = LibraryIndex()
        for url in try FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil) {
            guard url.pathExtension == "json",
                  let id = UUID(uuidString: url.deletingPathExtension().lastPathComponent) else { continue }
            do { result.books.append(NotebookSummary(try open(id))) }
            catch { result.unreadable.append(id) }
        }
        result.books.sort { $0.updatedAt > $1.updatedAt }
        return result
    }

    private func commit(_ book: Notebook) throws {
        try book.validate()
        try write(JSONEncoder().encode(book), file(book.id))
    }

    func create(name: String, paper: Paper) throws -> Notebook {
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let book = Notebook(name: name, paper: paper)
        guard !FileManager.default.fileExists(atPath: file(book.id).path) else { throw StoreError.conflict }
        try commit(book)
        return book
    }

    func rename(_ id: UUID, to name: String) throws {
        var book = try open(id)
        book.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        book.updatedAt = Date()
        try commit(book)
    }

    func trash(_ id: UUID, deleted: Bool) throws {
        var book = try open(id)
        book.deletedAt = deleted ? Date() : nil
        try commit(book)
    }

    func save(_ id: UUID, page: UUID, replacing revision: Int, ink: Data) throws {
        var book = try open(id)
        guard book.deletedAt == nil, book.page.id == page, book.page.revision == revision
        else { throw StoreError.conflict }
        book.page.revision += 1
        book.page.ink = ink
        book.updatedAt = Date()
        try commit(book)
    }
}
