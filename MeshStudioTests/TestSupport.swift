import Foundation
@testable import MeshStudio

enum Fixtures {
    static let red = RGBAColor(red: 1, green: 0, blue: 0)
    static let green = RGBAColor(red: 0, green: 1, blue: 0)
    static let blue = RGBAColor(red: 0, green: 0, blue: 1)
    static let white = RGBAColor(red: 1, green: 1, blue: 1)

    static func document(columns: Int = 3, rows: Int = 3, colors: [RGBAColor] = [Fixtures.red, Fixtures.green, Fixtures.blue, Fixtures.white]) -> MeshDocument {
        MeshDocument(
            name: "Test mesh",
            columns: columns,
            rows: rows,
            points: MeshDocument.evenGrid(columns: columns, rows: rows, colors: colors)
        )
    }
}

func isClose(_ a: Float, _ b: Float, tolerance: Float = 0.0001) -> Bool {
    abs(a - b) <= tolerance
}

func isClose(_ a: SIMD2<Float>, _ b: SIMD2<Float>, tolerance: Float = 0.0001) -> Bool {
    isClose(a.x, b.x, tolerance: tolerance) && isClose(a.y, b.y, tolerance: tolerance)
}
