import SwiftUI

@main
struct MeshStudioApp: App {
    @State private var store = MeshStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            GalleryView()
                .environment(store)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { store.flush() }
        }
    }
}
