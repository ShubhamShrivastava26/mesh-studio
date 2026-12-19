import SwiftUI

/// Edit one mesh: drag points, recolour them, resize the grid, animate, preview and export.
///
/// Every change is saved to the gallery as you go.
struct EditorView: View {
    enum Sheet: String, Identifiable {
        case palette, animate, export
        var id: String { rawValue }
    }

    @Environment(MeshStore.self) private var store
    @State private var model: EditorModel
    @State private var activeSheet: Sheet?
    @State private var showsHandles = true
    @State private var showsPreview = false

    init(document: MeshDocument) {
        _model = State(initialValue: EditorModel(document: document))
    }

    var body: some View {
        VStack(spacing: 16) {
            MeshCanvas(model: model, showsHandles: showsHandles)
                .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .strokeBorder(.white.opacity(0.25), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.25), radius: 24, y: 12)
                .padding(.horizontal, 20)

            EditorControls(model: model, activeSheet: $activeSheet) { showsPreview = true }
                .padding(.horizontal, 12)
        }
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background { backdrop }
        .navigationTitle(Binding(get: { model.document.name }, set: { model.rename($0) }))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .toolbar { toolbarContent }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .palette: PalettePasteSheet(model: model)
            case .animate: AnimatePanel(model: model)
            case .export: ExportView(document: model.document)
            }
        }
        .navigationDestination(isPresented: $showsPreview) {
            PreviewScreen(document: model.document)
        }
        .onChange(of: model.document) { _, document in
            store.save(document)
        }
    }

    /// A soft, blurred copy of the mesh behind everything, so the screen takes on its colours.
    private var backdrop: some View {
        MeshView(document: model.document)
            .blur(radius: 60)
            .overlay { Color(.systemBackground).opacity(0.55) }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .primaryAction) {
            Button("Undo", systemImage: "arrow.uturn.backward") { model.undo() }
                .disabled(!model.canUndo)
                .keyboardShortcut("z", modifiers: .command)
            Button("Redo", systemImage: "arrow.uturn.forward") { model.redo() }
                .disabled(!model.canRedo)
                .keyboardShortcut("z", modifiers: [.command, .shift])
            Button(
                showsHandles ? "Hide points" : "Show points",
                systemImage: showsHandles ? "circle.grid.3x3.fill" : "circle.grid.3x3"
            ) {
                withAnimation(.snappy) {
                    showsHandles.toggle()
                    if !showsHandles { model.select(nil) }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        EditorView(document: MeshPresets.starters[0])
    }
    .environment(MeshStore(fileURL: .temporaryDirectory.appending(path: "preview-meshes.json")))
}
