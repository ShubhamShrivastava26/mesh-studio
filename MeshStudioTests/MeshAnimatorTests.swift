import Foundation
import Testing
@testable import MeshStudio

struct MeshAnimatorTests {
    private func animatedDocument(columns: Int = 4, rows: Int = 4) -> MeshDocument {
        var document = Fixtures.document(columns: columns, rows: rows)
        document.animation = MeshAnimation(isEnabled: true, amount: 1, speed: 1)
        return document
    }

    @Test func stillWhenAnimationIsOff() {
        var document = animatedDocument()
        document.animation.isEnabled = false
        #expect(MeshAnimator.positions(for: document, at: 123.4) == document.positions)
    }

    @Test func stillWhenDriftIsZero() {
        var document = animatedDocument()
        document.animation.amount = 0
        #expect(MeshAnimator.positions(for: document, at: 123.4) == document.positions)
    }

    @Test(arguments: [0.0, 1.7, 42.0, 1_000_000.5])
    func cornersAndEdgesHoldTheFrame(time: Double) {
        let document = animatedDocument()
        let positions = MeshAnimator.positions(for: document, at: time)
        for index in positions.indices {
            let free = document.freedom(of: index)
            if free.x == 0 { #expect(positions[index].x == document.points[index].x) }
            if free.y == 0 { #expect(positions[index].y == document.points[index].y) }
            #expect((0...1).contains(positions[index].x) && (0...1).contains(positions[index].y))
        }
    }

    @Test func interiorPointsActuallyMove() {
        let document = animatedDocument()
        let positions = MeshAnimator.positions(for: document, at: 2.5)
        let interior = document.index(column: 1, row: 1)
        #expect(positions[interior] != document.points[interior].position)
    }

    @Test func driftNeverReachesANeighbour() {
        // Two neighbours drifting straight at each other must still leave a gap.
        let radius = MeshAnimator.driftRadius(columns: 4, rows: 4, amount: 1)
        #expect(radius * 2 < 1 / 3)
    }
}
