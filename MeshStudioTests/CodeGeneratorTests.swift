import Testing
@testable import MeshStudio

struct CodeGeneratorTests {
    @Test func staticCodeDescribesTheWholeMesh() {
        let document = Fixtures.document(columns: 4, rows: 3)
        let code = SwiftUICodeGenerator.code(for: document, includesAnimation: false)

        #expect(code.contains("struct TestMesh: View"))
        #expect(code.contains("width: 4,"))
        #expect(code.contains("height: 3,"))
        #expect(code.components(separatedBy: "Color(red:").count - 1 == 12)
        #expect(code.contains("[1.000, 1.000]"))
        #expect(!code.contains("TimelineView"))
    }

    @Test func animatedCodeOnlyWhenAnimationIsOn() {
        var document = Fixtures.document()
        #expect(!SwiftUICodeGenerator.code(for: document, includesAnimation: true).contains("TimelineView"))

        document.animation = .gentle
        let code = SwiftUICodeGenerator.code(for: document, includesAnimation: true)
        #expect(code.contains("TimelineView(.animation(paused: reduceMotion))"))
        #expect(code.contains("private let freedom: [SIMD2<Float>]"))
        #expect(code.contains("[0, 0], [1, 0], [0, 0]")) // top row: corner, edge, corner

        #expect(!SwiftUICodeGenerator.code(for: document, includesAnimation: false).contains("TimelineView"))
    }

    @Test func translucentColoursKeepTheirOpacity() {
        let document = Fixtures.document(colors: [RGBAColor(red: 1, green: 0, blue: 0, alpha: 0.5)])
        let code = SwiftUICodeGenerator.code(for: document, includesAnimation: false)
        #expect(code.contains("opacity: 0.500"))
    }

    @Test(arguments: [
        ("Sunrise", "SunriseMesh"),
        ("grape soda!", "GrapeSodaMesh"),
        ("Lava Mesh", "LavaMesh"),
        ("3am", "Mesh3am"),
        ("  ", "CustomMesh"),
    ])
    func typeNamesAreValidSwift(name: String, expected: String) {
        #expect(SwiftUICodeGenerator.typeName(for: name) == expected)
    }
}
