import SwiftUI

/// Home screen: your saved meshes, then starters to remix.
struct GalleryView: View {
    /// Where the editor was opened from, so the zoom transition can grow out of that tile.
    struct EditorRoute: Hashable {
        var document: MeshDocument
        var sourceID: UUID?
    }

    @Environment(MeshStore.self) private var store
    @Namespace private var zoom
    @State private var path: [EditorRoute] = []
    @State private var renaming: MeshDocument?
    @State private var renameText = ""

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16)]

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    yourMeshes
                    starters
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .navigationTitle("Mesh Studio")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("New mesh", systemImage: "plus") {
                        path.append(EditorRoute(document: MeshPresets.makeNew()))
                    }
                }
            }
            .navigationDestination(for: EditorRoute.self) { route in
                EditorView(document: route.document)
                    .zoomTransition(sourceID: route.sourceID, in: zoom)
            }
            .alert("Rename mesh", isPresented: isRenaming) {
                TextField("Name", text: $renameText)
                Button("Save") {
                    if let renaming { store.rename(renaming, to: renameText) }
                }
                Button("Cancel", role: .cancel) {}
            }
            .overlay(alignment: .bottom) {
                if let error = store.lastError {
                    Text(error)
                        .font(.footnote)
                        .padding(12)
                        .background(.regularMaterial, in: Capsule())
                        .padding()
                }
            }
        }
    }

    // MARK: Sections

    @ViewBuilder
    private var yourMeshes: some View {
        sectionHeader("Your meshes")
        if store.meshes.isEmpty {
            EmptyGalleryCard {
                path.append(EditorRoute(document: MeshPresets.makeNew()))
            }
        } else {
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(store.meshes) { document in
                    Button {
                        path.append(EditorRoute(document: document, sourceID: document.id))
                    } label: {
                        MeshTile(document: document)
                    }
                    .buttonStyle(.plain)
                    .matchedTransitionSource(id: document.id, in: zoom)
                    .contextMenu { menu(for: document) }
                }
            }
        }
    }

    @ViewBuilder
    private var starters: some View {
        sectionHeader("Starters", subtitle: "Open one to make your own copy.")
        LazyVGrid(columns: columns, spacing: 20) {
            ForEach(MeshPresets.starters) { starter in
                Button {
                    path.append(EditorRoute(document: MeshPresets.copy(of: starter), sourceID: starter.id))
                } label: {
                    MeshTile(document: starter)
                }
                .buttonStyle(.plain)
                .matchedTransitionSource(id: starter.id, in: zoom)
            }
        }
    }

    private func sectionHeader(_ title: String, subtitle: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.title2.weight(.bold))
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
        .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private func menu(for document: MeshDocument) -> some View {
        Button("Rename", systemImage: "pencil") {
            renameText = document.name
            renaming = document
        }
        Button("Duplicate", systemImage: "plus.square.on.square") {
            store.duplicate(document)
        }
        Divider()
        Button("Delete", systemImage: "trash", role: .destructive) {
            withAnimation { store.delete(document) }
        }
    }

    private var isRenaming: Binding<Bool> {
        Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })
    }
}

/// Shown before anything is saved: a dashed card that starts a new mesh.
private struct EmptyGalleryCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.tint)
                Text("Make your first mesh")
                    .font(.headline)
                Text("Or open a starter below. Anything you change is saved here.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
            .padding(.horizontal, 20)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 6]))
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }
}

private extension View {
    /// Zooms the editor out of the tile it came from; a plain push when there is no tile.
    @ViewBuilder
    func zoomTransition(sourceID: UUID?, in namespace: Namespace.ID) -> some View {
        if let sourceID {
            navigationTransition(.zoom(sourceID: sourceID, in: namespace))
        } else {
            self
        }
    }
}

#Preview {
    GalleryView()
        .environment(MeshStore(fileURL: .temporaryDirectory.appending(path: "preview-gallery.json")))
}
