import SwiftUI

/// Lays out content at a real iPhone size, then scales it down to fit,
/// so sample screens look right however much room there is.
struct PhoneFrame<Content: View>: View {
    static var designSize: CGSize { CGSize(width: 393, height: 852) }

    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { proxy in
            let design = Self.designSize
            let scale = min(proxy.size.width / design.width, proxy.size.height / design.height)
            content
                .frame(width: design.width, height: design.height)
                .clipShape(RoundedRectangle(cornerRadius: 55, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 55, style: .continuous)
                        .strokeBorder(Color.black, lineWidth: 10)
                }
                .scaleEffect(scale)
                .frame(width: design.width * scale, height: design.height * scale)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .shadow(color: .black.opacity(0.25), radius: 20, y: 10)
    }
}
