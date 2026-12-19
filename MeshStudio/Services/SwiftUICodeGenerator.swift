import Foundation

/// Turns a mesh into a self-contained SwiftUI view you can paste into any iOS 18 project.
enum SwiftUICodeGenerator {
    static func code(for document: MeshDocument, includesAnimation: Bool) -> String {
        let animates = includesAnimation && document.animation.isEnabled && document.animation.amount > 0
        return animates ? animatedCode(for: document) : staticCode(for: document)
    }

    /// A Swift type name from a mesh name: "grape soda!" becomes `GrapeSodaMesh`.
    static func typeName(for name: String) -> String {
        let words = name
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
        var base = words.map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined()
        if base.isEmpty { base = "Custom" }
        if base.first?.isNumber == true { return "Mesh" + base }
        return base.hasSuffix("Mesh") ? base : base + "Mesh"
    }

    // MARK: Templates

    private static func staticCode(for document: MeshDocument) -> String {
        let name = typeName(for: document.name)
        return """
        import SwiftUI

        /// "\(document.name)", made with Mesh Studio.
        struct \(name): View {
            var body: some View {
                MeshGradient(
                    width: \(document.columns),
                    height: \(document.rows),
                    points: [
        \(pointRows(document.positions, columns: document.columns, indent: 16))
                    ],
                    colors: [
        \(colorLines(document.colors, indent: 16))
                    ]
                )
                .ignoresSafeArea()
            }
        }

        #Preview {
            \(name)()
        }

        """
    }

    private static func animatedCode(for document: MeshDocument) -> String {
        let name = typeName(for: document.name)
        let radius = MeshAnimator.driftRadius(
            columns: document.columns, rows: document.rows, amount: document.animation.amount
        )
        let freedom = document.points.indices.map { document.freedom(of: $0) }
        return """
        import SwiftUI

        /// "\(document.name)", made with Mesh Studio. Drifts gently and holds still when Reduce Motion is on.
        struct \(name): View {
            @Environment(\\.accessibilityReduceMotion) private var reduceMotion

            private let points: [SIMD2<Float>] = [
        \(pointRows(document.positions, columns: document.columns, indent: 8))
            ]

            /// 0 pins a point on that axis, so corners stay put and edge points slide along their edge.
            private let freedom: [SIMD2<Float>] = [
        \(pointRows(freedom, columns: document.columns, indent: 8, decimals: 0))
            ]

            private let colors: [Color] = [
        \(colorLines(document.colors, indent: 8))
            ]

            private let drift: Float = \(format(radius, decimals: 4))
            private let speed: Double = \(format(Float(document.animation.speed), decimals: 2))

            var body: some View {
                TimelineView(.animation(paused: reduceMotion)) { context in
                    MeshGradient(
                        width: \(document.columns),
                        height: \(document.rows),
                        points: animatedPoints(at: context.date.timeIntervalSinceReferenceDate),
                        colors: colors
                    )
                }
                .ignoresSafeArea()
            }

            private func animatedPoints(at time: TimeInterval) -> [SIMD2<Float>] {
                let t = time * speed
                return points.indices.map { i in
                    let phase = Double(i) * 2.399963
                    let x = sin(t * 1.3 + phase) * 0.6 + sin(t * 0.7 + phase * 1.7) * 0.4
                    let y = cos(t * 1.1 + phase * 1.3) * 0.6 + cos(t * 0.5 + phase * 0.9) * 0.4
                    let offset = SIMD2<Float>(Float(x), Float(y)) * drift * freedom[i]
                    return (points[i] + offset).clamped(
                        lowerBound: SIMD2<Float>(repeating: 0),
                        upperBound: SIMD2<Float>(repeating: 1)
                    )
                }
            }
        }

        #Preview {
            \(name)()
        }

        """
    }

    // MARK: Formatting

    /// One grid row per line, so the code reads like the mesh looks.
    private static func pointRows(
        _ points: [SIMD2<Float>],
        columns: Int,
        indent: Int,
        decimals: Int = 3
    ) -> String {
        let padding = String(repeating: " ", count: indent)
        let rows = stride(from: 0, to: points.count, by: columns).map { start in
            points[start..<min(start + columns, points.count)]
                .map { "[\(format($0.x, decimals: decimals)), \(format($0.y, decimals: decimals))]" }
                .joined(separator: ", ")
        }
        return rows.map { padding + $0 }.joined(separator: ",\n")
    }

    private static func colorLines(_ colors: [RGBAColor], indent: Int) -> String {
        let padding = String(repeating: " ", count: indent)
        return colors.enumerated().map { index, color in
            let opacity = color.alpha < 1 ? ", opacity: \(format(Float(color.alpha), decimals: 3))" : ""
            let comma = index < colors.count - 1 ? "," : ""
            return padding
                + "Color(red: \(format(Float(color.red), decimals: 3)), "
                + "green: \(format(Float(color.green), decimals: 3)), "
                + "blue: \(format(Float(color.blue), decimals: 3))\(opacity))\(comma) // \(color.hexString)"
        }
        .joined(separator: "\n")
    }

    private static func format(_ value: Float, decimals: Int) -> String {
        String(format: "%.\(decimals)f", Double(value))
    }
}
