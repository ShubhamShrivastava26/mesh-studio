import Foundation

/// Starter meshes for the gallery, and fresh meshes for the New button.
enum MeshPresets {
    static let starters: [MeshDocument] = [
        starter(
            "Sunrise", columns: 3, rows: 3,
            colors: ["#FF5F6D", "#FF8C69", "#FFC371",
                     "#F857A6", "#FF7E79", "#FFD194",
                     "#7B2FF7", "#C850C0", "#FFB88C"],
            moves: [4: [0.62, 0.42]],
            animation: MeshAnimation(isEnabled: true, amount: 0.55, speed: 0.5)
        ),
        starter(
            "Lagoon", columns: 3, rows: 3,
            colors: ["#0F2027", "#1B4B5A", "#2C7873",
                     "#13547A", "#2BC0E4", "#80D0C7",
                     "#00B4DB", "#76E4C3", "#EAECC6"],
            moves: [4: [0.35, 0.60]],
            animation: MeshAnimation(isEnabled: true, amount: 0.6, speed: 0.4)
        ),
        starter(
            "Aurora", columns: 4, rows: 3,
            colors: ["#0B1026", "#1F2A68", "#2E1760", "#0B1026",
                     "#16A085", "#3EE6A7", "#7F5AF0", "#2CB5E8",
                     "#0B1026", "#123B5E", "#1B1F4B", "#0B1026"],
            moves: [5: [0.30, 0.62], 6: [0.72, 0.38]],
            animation: MeshAnimation(isEnabled: true, amount: 0.8, speed: 0.35)
        ),
        starter(
            "Grape Soda", columns: 3, rows: 3,
            colors: ["#2B0B3F", "#6A0DAD", "#B23AEE",
                     "#FF6EC7", "#C86DD7", "#3023AE",
                     "#FFB6E1", "#8E2DE2", "#4A00E0"],
            moves: [4: [0.45, 0.35]],
            animation: MeshAnimation(isEnabled: true, amount: 0.5, speed: 0.7)
        ),
        starter(
            "Citrus", columns: 3, rows: 3,
            colors: ["#F7FF00", "#DBF26E", "#FFB800",
                     "#A8E063", "#FFE259", "#FFA751",
                     "#56AB2F", "#F9D423", "#FF4E50"],
            moves: [4: [0.60, 0.60]],
            animation: MeshAnimation(isEnabled: true, amount: 0.45, speed: 0.6)
        ),
        starter(
            "Midnight", columns: 4, rows: 4,
            colors: ["#05060F", "#0D1B3E", "#1A1446", "#05060F",
                     "#102A5C", "#3A47D5", "#6A3093", "#120E2E",
                     "#0A1F44", "#00D2FF", "#A044FF", "#0D1B3E",
                     "#05060F", "#13245A", "#24104F", "#05060F"],
            moves: [5: [0.38, 0.28], 6: [0.70, 0.40], 9: [0.28, 0.70], 10: [0.62, 0.66]],
            animation: MeshAnimation(isEnabled: true, amount: 0.7, speed: 0.3)
        ),
    ]

    /// Palettes the New button picks from, so a blank mesh still looks good.
    static let palettes: [[String]] = [
        ["#FF9A8B", "#FF6A88", "#FF99AC", "#FAD0C4", "#FFD1FF", "#A18CD1", "#FBC2EB", "#8FD3F4", "#84FAB0"],
        ["#43E97B", "#38F9D7", "#4FACFE", "#00F2FE", "#667EEA", "#764BA2", "#30CFD0", "#330867", "#A8EDEA"],
        ["#F6D365", "#FDA085", "#F093FB", "#F5576C", "#FFECD2", "#FCB69F", "#FF9A9E", "#FECFEF", "#E0C3FC"],
        ["#0BA360", "#3CBA92", "#13547A", "#80D0C7", "#09203F", "#537895", "#D4FC79", "#96E6A1", "#2AF598"],
    ]

    /// A copy of a starter (or any mesh) with its own identity, ready to edit and save.
    static func copy(of document: MeshDocument, named name: String? = nil) -> MeshDocument {
        var copy = document
        copy.id = UUID()
        copy.name = name ?? document.name
        copy.createdAt = .now
        copy.updatedAt = .now
        return copy
    }

    /// A new 3x3 mesh with a random palette and a slightly off-centre middle point.
    static func makeNew() -> MeshDocument {
        let palette = (palettes.randomElement() ?? palettes[0]).compactMap(RGBAColor.init(hex:)).shuffled()
        var document = MeshDocument(
            name: "Untitled mesh",
            columns: 3,
            rows: 3,
            points: MeshDocument.evenGrid(columns: 3, rows: 3, colors: palette),
            animation: .off
        )
        document.movePoint(at: 4, to: [Float.random(in: 0.35...0.65), Float.random(in: 0.35...0.65)])
        return document
    }

    private static func starter(
        _ name: String,
        columns: Int,
        rows: Int,
        colors: [String],
        moves: [Int: SIMD2<Float>],
        animation: MeshAnimation
    ) -> MeshDocument {
        var document = MeshDocument(
            name: name,
            columns: columns,
            rows: rows,
            points: MeshDocument.evenGrid(columns: columns, rows: rows, colors: colors.compactMap(RGBAColor.init(hex:))),
            animation: animation,
            createdAt: .distantPast,
            updatedAt: .distantPast
        )
        for (index, position) in moves {
            document.movePoint(at: index, to: position)
        }
        return document
    }
}
