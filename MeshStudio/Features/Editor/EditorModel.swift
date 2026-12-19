import Foundation
import Observation

/// Editing state for one mesh: the document, the selected point and undo history.
///
/// Continuous edits, like a drag or a slider, are grouped into a single undo step:
/// the first change of a gesture records history and the rest just update the
/// document until `endContinuousChange()` is called.
@MainActor
@Observable
final class EditorModel {
    static let historyLimit = 100

    private(set) var document: MeshDocument
    private(set) var selectedIndex: Int?
    private(set) var undoStack: [MeshDocument] = []
    private(set) var redoStack: [MeshDocument] = []

    @ObservationIgnored private var isInContinuousChange = false

    init(document: MeshDocument) {
        self.document = document
    }

    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }

    var selectedPoint: MeshPoint? {
        selectedIndex.map { document.points[$0] }
    }

    // MARK: Selection

    func select(_ index: Int?) {
        endContinuousChange()
        if let index, !document.points.indices.contains(index) { return }
        selectedIndex = index
    }

    // MARK: Continuous edits

    func movePoint(at index: Int, to position: SIMD2<Float>) {
        let target = document.constrainedPosition(position, forPointAt: index)
        guard target != document.points[index].position else { return }
        beginContinuousChange()
        document.points[index].position = target
    }

    func setColor(_ color: RGBAColor, forPointAt index: Int) {
        guard document.points.indices.contains(index), document.points[index].color != color else { return }
        beginContinuousChange()
        document.points[index].color = color
    }

    /// For sliders: call `endContinuousChange()` when the user lets go.
    func setAnimation(_ animation: MeshAnimation) {
        guard animation != document.animation else { return }
        beginContinuousChange()
        document.animation = animation
    }

    func endContinuousChange() {
        isInContinuousChange = false
    }

    // MARK: One-step edits

    func setAnimationEnabled(_ isEnabled: Bool) {
        apply { $0.animation.isEnabled = isEnabled }
    }

    func setGridSize(columns: Int, rows: Int) {
        apply { $0 = $0.resized(columns: columns, rows: rows) }
        selectedIndex = nil
    }

    func shuffleColors() {
        apply { $0 = $0.shufflingColors() }
    }

    func applyPalette(_ palette: [RGBAColor]) {
        guard !palette.isEmpty else { return }
        apply { $0 = $0.applyingPalette(palette) }
    }

    func resetPositions() {
        apply { $0 = $0.resettingPositions() }
    }

    func rename(_ name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        apply { $0.name = trimmed }
    }

    // MARK: History

    func undo() {
        endContinuousChange()
        guard let previous = undoStack.popLast() else { return }
        redoStack.append(document)
        document = previous
        clampSelection()
    }

    func redo() {
        endContinuousChange()
        guard let next = redoStack.popLast() else { return }
        undoStack.append(document)
        document = next
        clampSelection()
    }

    private func apply(_ change: (inout MeshDocument) -> Void) {
        endContinuousChange()
        var updated = document
        change(&updated)
        guard updated != document else { return }
        recordUndo()
        document = updated
    }

    private func beginContinuousChange() {
        guard !isInContinuousChange else { return }
        isInContinuousChange = true
        recordUndo()
    }

    private func recordUndo() {
        undoStack.append(document)
        if undoStack.count > Self.historyLimit {
            undoStack.removeFirst(undoStack.count - Self.historyLimit)
        }
        redoStack.removeAll()
    }

    private func clampSelection() {
        if let selectedIndex, !document.points.indices.contains(selectedIndex) {
            self.selectedIndex = nil
        }
    }
}
