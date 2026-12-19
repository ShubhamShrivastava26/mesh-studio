import Foundation

/// Grid geometry: building, editing and resizing meshes without ever letting them tear.
extension MeshDocument {
    struct GridIndex: Hashable, Sendable {
        var column: Int
        var row: Int
    }

    /// The smallest gap kept between neighbouring points, so a drag can't fold the mesh over itself.
    static let minimumGap: Float = 0.02

    // MARK: Building

    /// Evenly spaced points, coloured from `colors` in reading order (repeating if short).
    static func evenGrid(columns: Int, rows: Int, colors: [RGBAColor]) -> [MeshPoint] {
        precondition(!colors.isEmpty, "Need at least one colour")
        var points: [MeshPoint] = []
        points.reserveCapacity(columns * rows)
        for row in 0..<rows {
            for column in 0..<columns {
                let position = evenPosition(column: column, row: row, columns: columns, rows: rows)
                let color = colors[(row * columns + column) % colors.count]
                points.append(MeshPoint(x: position.x, y: position.y, color: color))
            }
        }
        return points
    }

    static func evenPosition(column: Int, row: Int, columns: Int, rows: Int) -> SIMD2<Float> {
        SIMD2(Float(column) / Float(columns - 1), Float(row) / Float(rows - 1))
    }

    // MARK: Indexing

    func index(column: Int, row: Int) -> Int { row * columns + column }

    func gridIndex(of index: Int) -> GridIndex {
        GridIndex(column: index % columns, row: index / columns)
    }

    /// Which axes a point may move along: 1 means free, 0 means pinned.
    ///
    /// Corners are pinned on both axes. Points on the left and right edges can only
    /// move up and down; points on the top and bottom edges only left and right.
    /// That keeps the outline of the mesh a perfect rectangle, so it never tears.
    func freedom(of index: Int) -> SIMD2<Float> {
        let grid = gridIndex(of: index)
        let onLeftOrRight = grid.column == 0 || grid.column == columns - 1
        let onTopOrBottom = grid.row == 0 || grid.row == rows - 1
        return SIMD2(onLeftOrRight ? 0 : 1, onTopOrBottom ? 0 : 1)
    }

    func isCorner(_ index: Int) -> Bool { freedom(of: index) == .zero }

    // MARK: Editing

    /// Where a point would land if dragged towards `proposed`, after applying the edge rules
    /// and keeping it between its neighbours in the same row and column.
    func constrainedPosition(_ proposed: SIMD2<Float>, forPointAt index: Int) -> SIMD2<Float> {
        let grid = gridIndex(of: index)
        let current = points[index].position
        let free = freedom(of: index)
        var result = current

        if free.x != 0 {
            let lower = points[self.index(column: grid.column - 1, row: grid.row)].x + Self.minimumGap
            let upper = points[self.index(column: grid.column + 1, row: grid.row)].x - Self.minimumGap
            result.x = lower <= upper ? proposed.x.clamped(to: lower...upper) : current.x
        }
        if free.y != 0 {
            let lower = points[self.index(column: grid.column, row: grid.row - 1)].y + Self.minimumGap
            let upper = points[self.index(column: grid.column, row: grid.row + 1)].y - Self.minimumGap
            result.y = lower <= upper ? proposed.y.clamped(to: lower...upper) : current.y
        }
        return result
    }

    mutating func movePoint(at index: Int, to proposed: SIMD2<Float>) {
        points[index].position = constrainedPosition(proposed, forPointAt: index)
    }

    /// Colours every point from a palette in reading order, repeating it if it's shorter than the grid.
    func applyingPalette(_ palette: [RGBAColor]) -> MeshDocument {
        guard !palette.isEmpty else { return self }
        var copy = self
        for index in copy.points.indices {
            copy.points[index].color = palette[index % palette.count]
        }
        return copy
    }

    func shufflingColors<Generator: RandomNumberGenerator>(using generator: inout Generator) -> MeshDocument {
        var shuffled = self.colors
        shuffled.shuffle(using: &generator)
        return applyingPalette(shuffled)
    }

    func shufflingColors() -> MeshDocument {
        var generator = SystemRandomNumberGenerator()
        return shufflingColors(using: &generator)
    }

    /// Puts every point back on an even grid, keeping the colours.
    func resettingPositions() -> MeshDocument {
        var copy = self
        for index in copy.points.indices {
            let grid = gridIndex(of: index)
            copy.points[index].position = Self.evenPosition(
                column: grid.column, row: grid.row, columns: columns, rows: rows
            )
        }
        return copy
    }

    // MARK: Resizing

    /// A copy with a new grid size that keeps the look: each new point samples the old
    /// mesh's positions and colours, so bends and colour placement carry over.
    func resized(columns newColumns: Int, rows newRows: Int) -> MeshDocument {
        let newColumns = newColumns.clamped(to: Self.sizeRange)
        let newRows = newRows.clamped(to: Self.sizeRange)
        guard newColumns != columns || newRows != rows else { return self }

        var newPoints: [MeshPoint] = []
        newPoints.reserveCapacity(newColumns * newRows)
        for row in 0..<newRows {
            for column in 0..<newColumns {
                let gridX = Double(column) / Double(newColumns - 1) * Double(columns - 1)
                let gridY = Double(row) / Double(newRows - 1) * Double(rows - 1)
                newPoints.append(sample(gridX: gridX, gridY: gridY))
            }
        }

        var copy = self
        copy.columns = newColumns
        copy.rows = newRows
        copy.points = newPoints
        return copy
    }

    /// Bilinear blend of the four points around a fractional grid coordinate.
    ///
    /// Because the blend of two edge points stays on that edge, resized meshes keep
    /// their corners and edges exactly where the rules above expect them.
    func sample(gridX: Double, gridY: Double) -> MeshPoint {
        let column = min(Int(gridX.rounded(.down)), columns - 2)
        let row = min(Int(gridY.rounded(.down)), rows - 2)
        let fractionX = gridX - Double(column)
        let fractionY = gridY - Double(row)

        let topLeft = points[index(column: column, row: row)]
        let topRight = points[index(column: column + 1, row: row)]
        let bottomLeft = points[index(column: column, row: row + 1)]
        let bottomRight = points[index(column: column + 1, row: row + 1)]

        let top = Self.blend(topLeft, topRight, fractionX)
        let bottom = Self.blend(bottomLeft, bottomRight, fractionX)
        return Self.blend(top, bottom, fractionY)
    }

    private static func blend(_ a: MeshPoint, _ b: MeshPoint, _ fraction: Double) -> MeshPoint {
        let t = Float(fraction)
        // Equal values are kept as they are, so floating-point rounding can't nudge an edge point off its edge.
        func mix(_ from: Float, _ to: Float) -> Float { from == to ? from : (1 - t) * from + t * to }
        return MeshPoint(
            x: mix(a.x, b.x),
            y: mix(a.y, b.y),
            color: a.color.mixed(with: b.color, by: fraction)
        )
    }
}
