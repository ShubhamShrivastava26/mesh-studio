import Foundation
import Observation

/// The user's saved meshes, kept as one JSON file in Application Support.
///
/// Edits update memory straight away and reach disk shortly after, so dragging a
/// point doesn't write a file sixty times a second.
@MainActor
@Observable
final class MeshStore {
    /// Newest first.
    private(set) var meshes: [MeshDocument] = []
    private(set) var lastError: String?

    @ObservationIgnored private let fileURL: URL
    @ObservationIgnored private var pendingWrite: Task<Void, Never>?

    init(fileURL: URL = MeshStore.defaultFileURL) {
        self.fileURL = fileURL
        load()
    }

    nonisolated static var defaultFileURL: URL {
        URL.applicationSupportDirectory
            .appending(path: "MeshStudio", directoryHint: .isDirectory)
            .appending(path: "meshes.json", directoryHint: .notDirectory)
    }

    func mesh(withID id: UUID) -> MeshDocument? {
        meshes.first { $0.id == id }
    }

    /// Adds the mesh, or replaces the saved one with the same ID.
    func save(_ document: MeshDocument) {
        var document = document
        document.updatedAt = .now
        if let index = meshes.firstIndex(where: { $0.id == document.id }) {
            meshes.remove(at: index)
        }
        meshes.insert(document, at: 0)
        scheduleWrite()
    }

    @discardableResult
    func duplicate(_ document: MeshDocument) -> MeshDocument {
        let copy = MeshPresets.copy(of: document, named: "\(document.name) copy")
        save(copy)
        return copy
    }

    func rename(_ document: MeshDocument, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, var saved = mesh(withID: document.id) else { return }
        saved.name = trimmed
        save(saved)
    }

    func delete(_ document: MeshDocument) {
        meshes.removeAll { $0.id == document.id }
        scheduleWrite()
    }

    /// Writes any pending change now. Called when the app leaves the foreground.
    func flush() {
        guard pendingWrite != nil else { return }
        pendingWrite?.cancel()
        pendingWrite = nil
        write()
    }

    // MARK: Disk

    private func scheduleWrite() {
        pendingWrite?.cancel()
        pendingWrite = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled, let self else { return }
            self.pendingWrite = nil
            self.write()
        }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path()) else { return }
        do {
            let data = try Data(contentsOf: fileURL)
            meshes = try JSONDecoder.meshStudio
                .decode([MeshDocument].self, from: data)
                .sorted { $0.updatedAt > $1.updatedAt }
        } catch {
            // Keep the unreadable file aside rather than overwrite it on the next save.
            let backup = fileURL.deletingPathExtension().appendingPathExtension("unreadable.json")
            try? FileManager.default.removeItem(at: backup)
            try? FileManager.default.moveItem(at: fileURL, to: backup)
            lastError = "Your saved meshes couldn't be read, so a copy was kept aside."
        }
    }

    private func write() {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let data = try JSONEncoder.meshStudio.encode(meshes)
            try data.write(to: fileURL, options: [.atomic, .completeFileProtection])
            lastError = nil
        } catch {
            lastError = "Your latest change couldn't be saved."
        }
    }
}

extension JSONEncoder {
    static var meshStudio: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

extension JSONDecoder {
    static var meshStudio: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
