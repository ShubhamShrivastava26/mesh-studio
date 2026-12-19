import Testing
@testable import MeshStudio

struct MeshGridTests {
    @Test func evenGridSpansTheUnitSquare() {
        let document = Fixtures.document(columns: 4, rows: 3)
        #expect(document.points.count == 12)
        #expect(document.points.first?.position == SIMD2<Float>(0, 0))
        #expect(document.points.last?.position == SIMD2<Float>(1, 1))
        #expect(isClose(document.points[document.index(column: 1, row: 1)].position, SIMD2<Float>(1.0 / 3.0, 0.5)))
    }

    @Test func cornersArePinned() {
        var document = Fixtures.document()
        for corner in [0, 2, 6, 8] {
            let before = document.points[corner].position
            document.movePoint(at: corner, to: SIMD2<Float>(0.4, 0.6))
            #expect(document.points[corner].position == before)
            #expect(document.isCorner(corner))
        }
    }

    @Test func edgePointsSlideAlongTheirEdge() {
        var document = Fixtures.document()

        document.movePoint(at: 1, to: SIMD2<Float>(0.3, 0.4)) // top edge
        #expect(isClose(document.points[1].position, SIMD2<Float>(0.3, 0)))

        document.movePoint(at: 3, to: SIMD2<Float>(0.7, 0.8)) // left edge
        #expect(isClose(document.points[3].position, SIMD2<Float>(0, 0.8)))
    }

    @Test func interiorPointsStayBetweenTheirNeighbours() {
        var document = Fixtures.document()
        document.movePoint(at: 4, to: SIMD2<Float>(5, -5))
        let gap = MeshDocument.minimumGap
        #expect(isClose(document.points[4].position, SIMD2<Float>(1 - gap, gap)))
    }

    @Test(arguments: zip([2, 3, 4, 4, 2], [2, 4, 4, 2, 3]))
    func resizingKeepsTheFrame(columns: Int, rows: Int) {
        var original = Fixtures.document()
        original.movePoint(at: 4, to: SIMD2<Float>(0.7, 0.3))
        let resized = original.resized(columns: columns, rows: rows)

        #expect(resized.columns == columns)
        #expect(resized.rows == rows)
        #expect(resized.points.count == columns * rows)
        for index in resized.points.indices {
            let free = resized.freedom(of: index)
            let position = resized.points[index].position
            if free.x == 0 { #expect(position.x == 0 || position.x == 1) }
            if free.y == 0 { #expect(position.y == 0 || position.y == 1) }
        }
    }

    @Test func resizingKeepsCornerColours() {
        let original = Fixtures.document(colors: [
            Fixtures.red, Fixtures.white, Fixtures.green,
            Fixtures.white, Fixtures.white, Fixtures.white,
            Fixtures.blue, Fixtures.white, Fixtures.red,
        ])
        let resized = original.resized(columns: 4, rows: 2)
        #expect(resized.points[0].color == Fixtures.red)
        #expect(resized.points[3].color == Fixtures.green)
        #expect(resized.points[4].color == Fixtures.blue)
        #expect(resized.points[7].color == Fixtures.red)
    }

    @Test func resizingToTheSameSizeChangesNothing() {
        let document = Fixtures.document()
        #expect(document.resized(columns: 3, rows: 3) == document)
    }

    @Test func palettesRepeatAcrossTheGrid() {
        let document = Fixtures.document().applyingPalette([Fixtures.red, Fixtures.blue])
        #expect(document.colors == [
            Fixtures.red, Fixtures.blue, Fixtures.red,
            Fixtures.blue, Fixtures.red, Fixtures.blue,
            Fixtures.red, Fixtures.blue, Fixtures.red,
        ])
    }

    @Test func shufflingKeepsTheSameColours() {
        let document = Fixtures.document()
        var generator = SeededGenerator(seed: 42)
        let shuffled = document.shufflingColors(using: &generator)
        #expect(shuffled.colors.map(\.hexString).sorted() == document.colors.map(\.hexString).sorted())
        #expect(shuffled.positions == document.positions)
    }

    @Test func straighteningPutsPointsBackOnTheGrid() {
        var document = Fixtures.document()
        document.movePoint(at: 4, to: SIMD2<Float>(0.8, 0.2))
        #expect(document.resettingPositions().positions == Fixtures.document().positions)
    }

    @Test func everyStarterIsValid() {
        for starter in MeshPresets.starters {
            #expect(starter.points.count == starter.columns * starter.rows, "\(starter.name)")
            #expect(Set(starter.colors).count > 1, "\(starter.name) should use more than one colour")
        }
    }
}

/// A tiny deterministic generator so shuffles are repeatable in tests.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
