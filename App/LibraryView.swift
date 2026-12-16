import SwiftUI

private enum NameRequest: Identifiable {
    case new, rename(NotebookSummary)
    var id: String {
        if case .rename(let book) = self { return book.id.uuidString }
        return "new"
    }
}

struct LibraryView: View {
    let store: NotebookStore
    @State private var library = LibraryIndex()
    @State private var editor: EditorSession?
    @State private var trash = false
    @State private var busy = false
    @State private var failed = false
    @State private var request: NameRequest?
    @State private var removal: NotebookSummary?
    @State private var recovery: UUID?
    @State private var export: SourceDocument?
    @State private var exporting = false

    var body: some View {
        if let editor {
            EditorView(editor: editor, store: store) { self.editor = nil }
        } else {
            NavigationStack {
                content
                    .navigationTitle(trash ? "Trash" : "Notebooks")
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button(trash ? "Notebooks" : "Trash", systemImage: trash ? "books.vertical" : "trash") {
                                trash.toggle()
                            }
                        }
                        if !trash {
                            ToolbarItem(placement: .primaryAction) {
                                Button("New Notebook", systemImage: "plus") { request = .new }
                            }
                        }
                    }
            }
            .disabled(busy)
            .overlay { if busy { ProgressView() } }
            .onAppear { run {} }
            .sheet(item: $request) { item in
                NameForm(request: item) { title, paper in
                    request = nil
                    run {
                        switch item {
                        case .new:
                            let book = try await store.create(name: title, paper: paper)
                            editor = try EditorSession(book: book, store: store)
                        case .rename(let book):
                            try await store.rename(book.id, to: title)
                        }
                    }
                }
            }
            .confirmationDialog("Move notebook to Trash?", isPresented: Binding(
                get: { removal != nil }, set: { if !$0 { removal = nil } }
            ), titleVisibility: .visible, presenting: removal) { book in
                Button("Move to Trash", role: .destructive) {
                    run { try await store.trash(book.id, deleted: true) }
                }
            }
            .alert("Notebook needs recovery", isPresented: Binding(
                get: { recovery != nil }, set: { if !$0 { recovery = nil } }
            ), presenting: recovery) { id in
                Button("Export original") {
                    run {
                        export = SourceDocument(data: try await store.original(id))
                        exporting = true
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: { _ in Text("Paperly couldn’t read this file. The original is unchanged.") }
            .alert("Library operation failed", isPresented: $failed) {
                Button("Reload") { run {} }
                Button("Cancel", role: .cancel) {}
            } message: { Text("Check available storage and try again.") }
            .fileExporter(isPresented: $exporting, document: export, contentType: .json,
                          defaultFilename: "Recovery-\(UUID()).json") {
                if case .failure = $0 { failed = true }
                export = nil
            }
        }
    }

    private var content: some View {
        let books = library.books.filter { ($0.deletedAt != nil) == trash }
        return ScrollView {
            if !trash {
                ForEach(library.unreadable, id: \.self) { id in
                    Button("Recover unreadable notebook · \(id.uuidString.prefix(8))") { recovery = id }
                        .frame(minHeight: 44)
                }
            }
            if books.isEmpty && !busy {
                ContentUnavailableView {
                    Label(trash ? "Trash is empty" : "No notebooks yet", systemImage: trash ? "trash" : "book.closed")
                } actions: {
                    if !trash {
                        Button("Create notebook") { request = .new }.buttonStyle(.borderedProminent)
                    }
                }.padding(.top, 80)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 210), spacing: 16)], spacing: 16) {
                ForEach(books) { book in
                    VStack(alignment: .leading, spacing: 0) {
                        Button {
                            if trash {
                                run { try await store.trash(book.id, deleted: false) }
                            } else {
                                run {
                                    do { editor = try EditorSession(book: await store.open(book.id), store: store) }
                                    catch { recovery = book.id }
                                }
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                Image(systemName: trash ? "arrow.uturn.backward" : "book.closed")
                                    .font(.title).padding(.bottom, 14)
                                Text(book.name).font(.headline).lineLimit(2).foregroundStyle(.primary)
                                Text(trash ? "Restore" : book.paper.rawValue).font(.subheadline)
                            }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                        }.accessibilityLabel(trash ? "Restore \(book.name)" : book.name)
                        HStack {
                            Text(book.updatedAt, style: .date).font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            if !trash {
                                Menu {
                                    Button("Rename", systemImage: "pencil") { request = .rename(book) }
                                    Button("Move to Trash…", systemImage: "trash", role: .destructive) { removal = book }
                                } label: {
                                    Image(systemName: "ellipsis").frame(width: 44, height: 44)
                                }.accessibilityLabel("Options for \(book.name)")
                            }
                        }
                    }
                    .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 8)
                    .background(Color.surface, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(alignment: .leading) { Rectangle().fill(Color.evergreen).frame(width: 4) }
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }.padding(20)
        }.background(Color.workspace)
    }

    private func run(_ action: @escaping @MainActor () async throws -> Void) {
        guard !busy else { return }
        busy = true
        Task {
            defer { busy = false }
            do {
                try await action()
                if editor == nil { library = try await store.list() }
            } catch { failed = true }
        }
    }
}

private struct NameForm: View {
    let request: NameRequest
    let submit: (String, Paper) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var paper = Paper.ruled

    var body: some View {
        NavigationStack {
            Form {
                TextField("Notebook name", text: $name)
                if case .new = request {
                    Picker("A4 paper", selection: $paper) {
                        ForEach(Paper.allCases, id: \.self) { Text($0.rawValue) }
                    }.pickerStyle(.segmented)
                }
            }
            .navigationTitle(request.id == "new" ? "New notebook" : "Rename notebook")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(request.id == "new" ? "Create" : "Save") { submit(name, paper) }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .onAppear { if case .rename(let book) = request { name = book.name } }
        .presentationDetents([.medium, .large])
    }
}
