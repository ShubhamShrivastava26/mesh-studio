import Testing
@testable import MeshStudio

@MainActor
struct EditorModelTests {
    @Test func aWholeDragIsOneUndoStep() {
        let original = Fixtures.document()
        let model = EditorModel(document: original)

        model.select(4)
        model.movePoint(at: 4, to: SIMD2<Float>(0.55, 0.5))
        model.movePoint(at: 4, to: SIMD2<Float>(0.6, 0.45))
        model.movePoint(at: 4, to: SIMD2<Float>(0.65, 0.4))
        model.endContinuousChange()

        #expect(model.undoStack.count == 1)
        model.undo()
        #expect(model.document == original)
    }

    @Test func redoRestoresAndNewEditsClearIt() {
        let model = EditorModel(document: Fixtures.document())
        model.rename("Changed")
        let renamed = model.document

        model.undo()
        #expect(model.canRedo)
        model.redo()
        #expect(model.document == renamed)

        model.undo()
        model.setGridSize(columns: 4, rows: 4)
        #expect(!model.canRedo)
    }

    @Test func movesThatChangeNothingLeaveNoHistory() {
        let model = EditorModel(document: Fixtures.document())
        model.movePoint(at: 0, to: SIMD2<Float>(0.5, 0.5)) // a pinned corner
        #expect(!model.canUndo)
    }

    @Test func resizingClearsTheSelection() {
        let model = EditorModel(document: Fixtures.document())
        model.select(8)
        model.setGridSize(columns: 2, rows: 2)
        #expect(model.selectedIndex == nil)
        #expect(model.document.points.count == 4)
    }

    @Test func colourEditsOnOnePointMerge() {
        let model = EditorModel(document: Fixtures.document())
        model.select(1)
        model.setColor(Fixtures.red, forPointAt: 1)
        model.setColor(Fixtures.blue, forPointAt: 1)
        #expect(model.undoStack.count == 1)

        model.select(2)
        model.setColor(Fixtures.green, forPointAt: 2)
        #expect(model.undoStack.count == 2)
    }

    @Test func historyIsCapped() {
        let model = EditorModel(document: Fixtures.document())
        for step in 0..<(EditorModel.historyLimit + 20) {
            model.rename("Name \(step)")
        }
        #expect(model.undoStack.count == EditorModel.historyLimit)
    }
}
