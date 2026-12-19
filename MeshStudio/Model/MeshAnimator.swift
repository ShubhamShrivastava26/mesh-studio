import Foundation

/// Works out where each point sits at a moment in time when a mesh is animating.
///
/// Every point traces its own smooth loop, a sum of two sine waves per axis with a
/// phase based on the golden angle so neighbours never move in step. The same maths
/// is written out by `SwiftUICodeGenerator`, so exported code moves exactly like the
/// preview in the app.
enum MeshAnimator {
    /// The largest drift, as a share of the gap between neighbouring points, at amount 1.
    static let maximumDriftRatio: Float = 0.35

    /// How far, in unit-square terms, points drift for a given mesh and animation.
    static func driftRadius(columns: Int, rows: Int, amount: Double) -> Float {
        let spacing = min(1 / Float(columns - 1), 1 / Float(rows - 1))
        return spacing * maximumDriftRatio * Float(amount.clamped(to: MeshAnimation.amountRange))
    }

    /// Point positions at `time` (seconds). Uses the document's own animation unless one is passed in.
    static func positions(
        for document: MeshDocument,
        animation: MeshAnimation? = nil,
        at time: TimeInterval
    ) -> [SIMD2<Float>] {
        let animation = animation ?? document.animation
        let base = document.positions
        guard animation.isEnabled, animation.amount > 0 else { return base }

        let radius = driftRadius(columns: document.columns, rows: document.rows, amount: animation.amount)
        let scaledTime = time * animation.speed
        return base.indices.map { index in
            let offset = wave(index: index, time: scaledTime) * radius * document.freedom(of: index)
            return (base[index] + offset).clamped(
                lowerBound: SIMD2<Float>(repeating: 0),
                upperBound: SIMD2<Float>(repeating: 1)
            )
        }
    }

    /// A smooth looping offset in `-1...1` on each axis for the point at `index`.
    static func wave(index: Int, time: Double) -> SIMD2<Float> {
        let phase = Double(index) * 2.399963 // the golden angle, in radians
        let x = sin(time * 1.3 + phase) * 0.6 + sin(time * 0.7 + phase * 1.7) * 0.4
        let y = cos(time * 1.1 + phase * 1.3) * 0.6 + cos(time * 0.5 + phase * 0.9) * 0.4
        return SIMD2(Float(x), Float(y))
    }
}
