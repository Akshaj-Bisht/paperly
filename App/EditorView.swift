import SwiftUI
import UniformTypeIdentifiers
import PencilKit

struct SourceDocument: FileDocument {
    static let readableContentTypes: [UTType] = [.json]
    let data: Data

    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        guard let bytes = configuration.file.regularFileContents else { throw StoreError.invalid }
        data = bytes
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

struct EditorView: View {
    @ObservedObject var editor: EditorSession
    let store: NotebookStore
    let close: () -> Void
    @Environment(\.scenePhase) private var phase
    @State private var busy = false
    @State private var export: SourceDocument?
    @State private var exporting = false
    @State private var exportError = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { finish(leaving: true) } label: {
                    Image(systemName: "chevron.left").frame(width: 44, height: 44)
                }.accessibilityLabel("Library")
                Text(editor.book.name).font(.headline).lineLimit(1)
                Spacer()
                if editor.autosave.state != .failed {
                    Text(editor.autosave.state == .saved ? "Saved" : "Saving…")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Button { finish(leaving: false) } label: {
                    Image(systemName: "square.and.arrow.up").frame(width: 44, height: 44)
                }.accessibilityLabel("Export editable notebook")
            }.padding(.horizontal, 8)
            if editor.autosave.state == .failed {
                HStack {
                    Text("Ink is unsaved. Keep Paperly open.").foregroundStyle(.red)
                    Button("Retry") { Task { _ = await editor.flush() } }.frame(minHeight: 44)
                }
            }
            Divider()
            ToolShelf(editor: editor)
            Divider()
            PageView(editor: editor).background(Color.workspace)
            HStack {
                Text("Page 1 of 1")
                Spacer()
                Text(editor.finger ? "Touch drawing · Pan with two fingers" : "Pencil only · Pan with one finger")
            }.font(.caption).foregroundStyle(.secondary).padding(.horizontal, 16).padding(.vertical, 6)
        }
        .background(Color.surface)
        .disabled(busy)
        .onChange(of: phase) { _, new in
            if new != .active { editor.suspend() }
        }
        .fileExporter(isPresented: $exporting, document: export, contentType: .json,
                      defaultFilename: "Paperly-\(editor.book.id).paperly.json") {
            if case .failure = $0 { exportError = true }
            export = nil
        }
        .alert("Couldn’t export the notebook", isPresented: $exportError) { Button("OK") {} }
    }

    private func finish(leaving: Bool) {
        guard !busy else { return }
        busy = true
        editor.canvas.isUserInteractionEnabled = false
        Task {
            defer {
                editor.canvas.isUserInteractionEnabled = true
                busy = false
            }
            guard await editor.flush() else { return }
            if leaving {
                editor.canvas.delegate = nil
                close()
            } else {
                do {
                    export = SourceDocument(data: try await store.original(editor.book.id))
                    exporting = true
                } catch { exportError = true }
            }
        }
    }
}

private struct ToolShelf: View {
    @ObservedObject var editor: EditorSession
    @State private var settings = false
    private let presets: [(String, UIColor)] = [
        ("Graphite", UIColor(red: 0.10, green: 0.13, blue: 0.12, alpha: 1)),
        ("Navy", UIColor(red: 0.10, green: 0.24, blue: 0.47, alpha: 1)),
        ("Brick", UIColor(red: 0.76, green: 0.19, blue: 0.15, alpha: 1)),
        ("Pine", UIColor(red: 0.14, green: 0.42, blue: 0.31, alpha: 1))
    ]

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 2) {
                icon("Undo", "arrow.uturn.backward") { editor.history(redo: false) }.disabled(!editor.canUndo)
                icon("Redo", "arrow.uturn.forward") { editor.history(redo: true) }.disabled(!editor.canRedo)
                Divider().frame(height: 24)
                ForEach(Instrument.allCases, id: \.self) { tool in
                    icon(tool.rawValue, tool.symbol, selected: editor.instrument == tool) {
                        if editor.instrument == tool, tool.ink != nil { settings = true }
                        else { editor.instrument = tool }
                    }
                }
                if let ink = editor.instrument.ink {
                    Divider().frame(height: 24)
                    Button {
                        settings = true
                    } label: {
                        HStack {
                            swatch(editor.style.color)
                            Text(Double(editor.style.width).formatted(.number.precision(.fractionLength(1))))
                                .monospacedDigit()
                        }.padding(.horizontal, 8).frame(minHeight: 44)
                    }
                    .accessibilityLabel("Ink color and width")
                    .popover(isPresented: $settings) {
                        VStack(alignment: .leading, spacing: 16) {
                            Text(editor.instrument.rawValue).font(.headline)
                            ColorPicker("Color", selection: Binding(
                                get: { Color(uiColor: editor.style.color) },
                                set: { editor.style.apply(UIColor($0)) }
                            ), supportsOpacity: false)
                            Text("Width \(editor.style.width, specifier: "%.1f") pt")
                            Slider(value: $editor.style.width, in: ink.validWidthRange)
                                .accessibilityLabel("Stroke width")
                        }.padding(20).frame(width: 280).presentationCompactAdaptation(.popover)
                    }
                    ForEach(presets.indices, id: \.self) { index in
                        let preset = presets[index]
                        Button { editor.style.apply(preset.1) } label: {
                            swatch(preset.1).frame(width: 44, height: 44)
                        }.accessibilityLabel(preset.0)
                    }
                }
                Divider().frame(height: 24)
                icon("Draw with finger", "hand.draw", selected: editor.finger) { editor.finger.toggle() }
            }.padding(.horizontal, 8).frame(minWidth: 0).padding(.vertical, 4)
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(.center, for: .alignment)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func swatch(_ color: UIColor) -> some View {
        Circle().fill(Color(uiColor: color)).frame(width: 21, height: 21)
            .overlay(Circle().stroke(.gray.opacity(0.6)))
    }

    private func icon(_ title: String, _ symbol: String, selected: Bool = false,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.title3).frame(width: 44, height: 44)
                .background(selected ? Color.accentColor.opacity(0.14) : .clear, in: RoundedRectangle(cornerRadius: 9))
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(selected ? Color.accentColor : .clear))
        }
        .accessibilityLabel(title).help(title)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
