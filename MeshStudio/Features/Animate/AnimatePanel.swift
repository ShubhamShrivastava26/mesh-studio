import SwiftUI

/// A small sheet over the editor for turning drift on and tuning it, with the mesh still visible behind.
struct AnimatePanel: View {
    let model: EditorModel
    @Environment(\.dismiss) private var dismiss

    private var animation: MeshAnimation { model.document.animation }

    var body: some View {
        NavigationStack {
            Form {
                Toggle("Animate", isOn: Binding(
                    get: { animation.isEnabled },
                    set: { model.setAnimationEnabled($0) }
                ))

                Section {
                    slider(
                        "Drift",
                        value: \.amount,
                        in: MeshAnimation.amountRange,
                        low: "Still",
                        high: "Wide"
                    )
                    slider(
                        "Speed",
                        value: \.speed,
                        in: MeshAnimation.speedRange,
                        low: "Slow",
                        high: "Lively"
                    )
                } footer: {
                    Text("Corners stay put and edge points glide along their edge, so the gradient always fills its frame.")
                }
                .disabled(!animation.isEnabled)
            }
            .navigationTitle("Animate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.height(340), .medium])
        .presentationBackgroundInteraction(.enabled(upThrough: .height(340)))
        .presentationBackground(.thinMaterial)
    }

    private func slider(
        _ title: String,
        value keyPath: WritableKeyPath<MeshAnimation, Double>,
        in range: ClosedRange<Double>,
        low: String,
        high: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
            HStack {
                Text(low).font(.caption).foregroundStyle(.secondary)
                Slider(
                    value: Binding(
                        get: { animation[keyPath: keyPath] },
                        set: { newValue in
                            var updated = animation
                            updated[keyPath: keyPath] = newValue
                            model.setAnimation(updated)
                        }
                    ),
                    in: range,
                    onEditingChanged: { isEditing in
                        if !isEditing { model.endContinuousChange() }
                    }
                )
                .accessibilityLabel(title)
                Text(high).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
