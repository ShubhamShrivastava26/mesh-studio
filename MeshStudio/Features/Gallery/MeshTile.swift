import SwiftUI

/// A gallery card: the mesh drifting slowly, with its name and grid size.
struct MeshTile: View {
    let document: MeshDocument

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MeshView(
                document: document,
                animation: document.animation.isEnabled ? document.animation : .galleryDrift,
                minimumFrameInterval: 1 / 30
            )
            .aspectRatio(3 / 4, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.12), radius: 12, y: 6)

            VStack(alignment: .leading, spacing: 2) {
                Text(document.name)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Text("\(document.columns) × \(document.rows) grid")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(document.name)
        .accessibilityValue("\(document.columns) by \(document.rows) mesh")
        .accessibilityAddTraits(.isButton)
    }
}
