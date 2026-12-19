import SwiftUI

/// Draws a mesh document with SwiftUI's `MeshGradient`, still or drifting.
struct MeshView: View {
    let document: MeshDocument
    /// The drift to play; `nil` draws the mesh still.
    var animation: MeshAnimation? = nil
    /// Caps the frame rate, useful when many meshes animate at once.
    var minimumFrameInterval: Double? = nil

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if let animation, animation.isEnabled, !reduceMotion {
            TimelineView(.animation(minimumInterval: minimumFrameInterval)) { context in
                gradient(points: MeshAnimator.positions(
                    for: document,
                    animation: animation,
                    at: context.date.timeIntervalSinceReferenceDate
                ))
            }
        } else {
            gradient(points: document.positions)
        }
    }

    private func gradient(points: [SIMD2<Float>]) -> some View {
        MeshGradient(
            width: document.columns,
            height: document.rows,
            points: points,
            colors: document.points.map(\.color.swiftUIColor)
        )
    }
}

#Preview {
    MeshView(document: MeshPresets.starters[0], animation: .gentle)
        .ignoresSafeArea()
}
