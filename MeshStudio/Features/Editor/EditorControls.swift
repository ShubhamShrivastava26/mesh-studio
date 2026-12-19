import SwiftUI

/// The floating panel under the artboard: the selected point's colour, then the tools.
struct EditorControls: View {
    let model: EditorModel
    @Binding var activeSheet: EditorView.Sheet?
    let onPreview: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            if let index = model.selectedIndex, let point = model.selectedPoint {
                selectedPointRow(index: index, point: point)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                Divider()
            }
            toolRow
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.18), radius: 20, y: 8)
        .animation(.snappy, value: model.selectedIndex)
    }

    private func selectedPointRow(index: Int, point: MeshPoint) -> some View {
        HStack(spacing: 12) {
            ColorPicker(
                "Point colour",
                selection: Binding(
                    get: { point.color.swiftUIColor },
                    set: { model.setColor(RGBAColor($0), forPointAt: index) }
                ),
                supportsOpacity: false
            )
            .labelsHidden()

            VStack(alignment: .leading, spacing: 2) {
                Text("Point colour")
                    .font(.subheadline.weight(.semibold))
                Text(point.color.hexString)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }

            Spacer()

            Button("Done") { model.select(nil) }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
        }
    }

    private var toolRow: some View {
        HStack(spacing: 0) {
            gridMenu
            tool("Shuffle", systemImage: "shuffle") { model.shuffleColors() }
            tool("Palette", systemImage: "swatchpalette") { activeSheet = .palette }
            tool("Animate", systemImage: "wind") { activeSheet = .animate }
            tool("Preview", systemImage: "iphone") { onPreview() }
            tool("Export", systemImage: "square.and.arrow.up") { activeSheet = .export }
        }
        .labelStyle(ToolLabelStyle())
    }

    private var gridMenu: some View {
        Menu {
            Picker("Columns", selection: Binding(
                get: { model.document.columns },
                set: { model.setGridSize(columns: $0, rows: model.document.rows) }
            )) {
                ForEach(MeshDocument.sizeRange, id: \.self) { Text("\($0) columns").tag($0) }
            }
            .pickerStyle(.menu)

            Picker("Rows", selection: Binding(
                get: { model.document.rows },
                set: { model.setGridSize(columns: model.document.columns, rows: $0) }
            )) {
                ForEach(MeshDocument.sizeRange, id: \.self) { Text("\($0) rows").tag($0) }
            }
            .pickerStyle(.menu)

            Divider()

            Button("Straighten points", systemImage: "arrow.uturn.backward") { model.resetPositions() }
        } label: {
            Label("\(model.document.columns)×\(model.document.rows)", systemImage: "square.grid.3x3")
                .frame(maxWidth: .infinity)
        }
        .accessibilityLabel("Grid size, \(model.document.columns) by \(model.document.rows)")
    }

    private func tool(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .frame(maxWidth: .infinity)
        }
    }
}

/// Icon over a small caption, like a tab bar.
private struct ToolLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(spacing: 4) {
            configuration.icon
                .font(.title3)
                .frame(height: 24)
            configuration.title
                .font(.caption2.weight(.medium))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .foregroundStyle(.primary)
        .contentShape(Rectangle())
    }
}
