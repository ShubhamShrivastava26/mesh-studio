import Foundation
import Testing
@testable import MeshStudio

@MainActor
struct MeshStoreTests {
    private let fileURL = URL.temporaryDirectory
        .appending(path: "MeshStoreTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        .appending(path: "meshes.json")

    @Test func savedMeshesSurviveARelaunch() throws {
        let store = MeshStore(fileURL: fileURL)
        var document = Fixtures.document()
        document.name = "Keep me"
        store.save(document)
        store.flush()

        let reopened = MeshStore(fileURL: fileURL)
        #expect(reopened.meshes.map(\.id) == [document.id])
        #expect(reopened.mesh(withID: document.id)?.name == "Keep me")
        #expect(reopened.mesh(withID: document.id)?.points == document.points)
    }

    @Test func newestFirst() {
        let store = MeshStore(fileURL: fileURL)
        let first = Fixtures.document()
        let second = Fixtures.document()
        store.save(first)
        store.save(second)
        #expect(store.meshes.map(\.id) == [second.id, first.id])

        store.save(first)
        #expect(store.meshes.map(\.id) == [first.id, second.id])
    }

    @Test func duplicateRenameAndDelete() {
        let store = MeshStore(fileURL: fileURL)
        let original = Fixtures.document()
        store.save(original)

        let copy = store.duplicate(original)
        #expect(copy.id != original.id)
        #expect(copy.name == "Test mesh copy")

        store.rename(copy, to: "  Renamed  ")
        #expect(store.mesh(withID: copy.id)?.name == "Renamed")

        store.delete(original)
        #expect(store.meshes.map(\.id) == [copy.id])
    }

    @Test func unreadableFilesAreKeptAside() throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: fileURL)

        let store = MeshStore(fileURL: fileURL)
        #expect(store.meshes.isEmpty)
        #expect(store.lastError != nil)
        #expect(!FileManager.default.fileExists(atPath: fileURL.path()))
    }
}
