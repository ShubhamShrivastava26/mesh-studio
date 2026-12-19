import SwiftUI

/// Paste a list of hex codes to colour the whole grid at once.
struct PalettePasteSheet: View {
    let model: EditorModel
    @Environment(\.dismiss) private var dismiss
    @State private var text: String

    init(model: EditorModel) {
        self.model = model
        _text = State(initialValue: HexPalette.format(model.document.colors))
    }

    private var palette: [RGBAColor] { HexPalette.parse(text) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextEditor(text: $text)
                        .font(.body.monospaced())
                        .frame(minHeight: 140)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                        .accessibilityLabel("Hex codes")
                } footer: {
                    Text("Paste hex codes from Figma, Coolors or code, separated by spaces, commas or new lines. They fill the grid in reading order and repeat if there are fewer than \(model.document.points.count).")
                }

                Section("Preview") {
                    if palette.isEmpty {
                        Text("No hex codes found yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        swatches
                    }
                }
            }
            .navigationTitle("Paste a palette")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        model.applyPalette(palette)
                        dismiss()
                    }
                    .disabled(palette.isEmpty)
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Paste from clipboard", systemImage: "doc.on.clipboard") {
                        if let pasted = UIPasteboard.general.string { text = pasted }
                    }
                }
            }
        }
    }

    private var swatches: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: model.document.columns), spacing: 8) {
            ForEach(0..<model.document.points.count, id: \.self) { index in
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(palette[index % palette.count].swiftUIColor)
                    .frame(height: 36)
                    .accessibilityLabel(palette[index % palette.count].hexString)
            }
        }
        .padding(.vertical, 4)
    }
}
