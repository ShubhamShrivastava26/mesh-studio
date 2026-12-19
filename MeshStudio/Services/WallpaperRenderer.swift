import SwiftUI
import UIKit

/// Renders a mesh to an image the size of the current iPhone screen.
@MainActor
enum WallpaperRenderer {
    struct Screen {
        var size: CGSize
        var scale: CGFloat
    }

    /// The size and scale of the screen the app is showing on.
    static var currentScreen: Screen {
        let screen = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.screen }
            .first
        guard let screen else { return Screen(size: CGSize(width: 393, height: 852), scale: 3) }
        return Screen(size: screen.bounds.size, scale: screen.scale)
    }

    static func image(for document: MeshDocument, screen: Screen = currentScreen) -> UIImage? {
        let content = MeshView(document: document)
            .frame(width: screen.size.width, height: screen.size.height)
        let renderer = ImageRenderer(content: content)
        renderer.scale = screen.scale
        renderer.isOpaque = true
        return renderer.uiImage
    }
}
