import SwiftUI

/// The artboard: the mesh with a handle on every point.
///
/// Drags are measured from where the point started, not from the finger, so a
/// point never jumps when you grab it slightly off-centre.
struct MeshCanvas: View {
    let model: EditorModel
    var showsHandles = true

    @State private var drag: (index: Int, start: SIMD2<Float>)?
    private static let coordinateSpace = "artboard"

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                MeshView(document: model.document, animation: model.document.animation)
                    .contentShape(Rectangle())
                    .onTapGesture { model.select(nil) }
                    .accessibilityHidden(true)

                if showsHandles {
                    ForEach(model.document.points.indices, id: \.self) { index in
                        handle(at: index, in: size)
                    }
                    .transition(.opacity)
                }
            }
            .coordinateSpace(.named(Self.coordinateSpace))
        }
        .sensoryFeedback(.selection, trigger: model.selectedIndex)
    }

    private func handle(at index: Int, in size: CGSize) -> some View {
        let point = model.document.points[index]
        let grid = model.document.gridIndex(of: index)
        return PointHandle(
            color: point.color.swiftUIColor,
            isSelected: model.selectedIndex == index,
            isPinned: model.document.isCorner(index)
        )
        .position(x: CGFloat(point.x) * size.width, y: CGFloat(point.y) * size.height)
        .gesture(dragGesture(for: index, in: size))
        .accessibilityElement()
        .accessibilityLabel("Point, row \(grid.row + 1), column \(grid.column + 1)")
        .accessibilityValue(point.color.hexString)
        .accessibilityHint(model.document.isCorner(index) ? "Corner points stay in place." : "Drag to bend the gradient.")
        .accessibilityAddTraits(model.selectedIndex == index ? [.isButton, .isSelected] : .isButton)
        .accessibilityAction { model.select(index) }
    }

    private func dragGesture(for index: Int, in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.coordinateSpace))
            .onChanged { value in
                if drag?.index != index {
                    drag = (index, model.document.points[index].position)
                    model.select(index)
                }
                guard let start = drag?.start, size.width > 0, size.height > 0 else { return }
                let translation = SIMD2<Float>(
                    Float(value.translation.width / size.width),
                    Float(value.translation.height / size.height)
                )
                model.movePoint(at: index, to: start + translation)
            }
            .onEnded { _ in
                drag = nil
                model.endContinuousChange()
            }
    }
}
