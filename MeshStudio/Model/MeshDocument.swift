import Foundation

/// One control point of a mesh: where it sits in the unit square, and its colour.
struct MeshPoint: Codable, Hashable, Sendable {
    /// Horizontal position, 0 at the left edge and 1 at the right.
    var x: Float
    /// Vertical position, 0 at the top edge and 1 at the bottom.
    var y: Float
    var color: RGBAColor

    var position: SIMD2<Float> {
        get { SIMD2(x, y) }
        set {
            x = newValue.x
            y = newValue.y
        }
    }
}

/// How a mesh drifts on its own when animation is on.
struct MeshAnimation: Codable, Hashable, Sendable {
    var isEnabled: Bool
    /// How far points wander, from 0 (still) to 1 (about a third of the gap to their neighbours).
    var amount: Double
    /// How quickly they wander, from 0.1 (slow) to 2 (lively).
    var speed: Double

    static let amountRange: ClosedRange<Double> = 0...1
    static let speedRange: ClosedRange<Double> = 0.1...2

    static let off = MeshAnimation(isEnabled: false, amount: 0.5, speed: 0.6)
    static let gentle = MeshAnimation(isEnabled: true, amount: 0.5, speed: 0.6)
    /// The slow drift gallery tiles use, so even still meshes feel alive there.
    static let galleryDrift = MeshAnimation(isEnabled: true, amount: 0.6, speed: 0.35)
}

/// A saved mesh gradient design.
///
/// Points are stored row-major: the point at `column`, `row` lives at
/// `row * columns + column`, which is the order `MeshGradient` expects.
struct MeshDocument: Codable, Identifiable, Hashable, Sendable {
    /// Grids can be 2 to 4 points wide and tall.
    static let sizeRange = 2...4

    var id: UUID
    var name: String
    var columns: Int
    var rows: Int
    var points: [MeshPoint]
    var animation: MeshAnimation
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        columns: Int,
        rows: Int,
        points: [MeshPoint],
        animation: MeshAnimation = .off,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        precondition(Self.sizeRange.contains(columns) && Self.sizeRange.contains(rows), "Grid must be 2x2 to 4x4")
        precondition(points.count == columns * rows, "Expected \(columns * rows) points, got \(points.count)")
        self.id = id
        self.name = name
        self.columns = columns
        self.rows = rows
        self.points = points
        self.animation = animation
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var positions: [SIMD2<Float>] { points.map(\.position) }
    var colors: [RGBAColor] { points.map(\.color) }
}
