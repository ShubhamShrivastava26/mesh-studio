import SwiftUI

/// The draggable dot on each mesh point. Corners are drawn as rounded squares
/// to show they're pinned; everything else is a circle.
struct PointHandle: View {
    let color: Color
    let isSelected: Bool
    let isPinned: Bool

    var body: some View {
        let shape = isPinned ? AnyShape(RoundedRectangle(cornerRadius: 7, style: .continuous)) : AnyShape(Circle())
        let size: CGFloat = isSelected ? 32 : 24

        shape
            .fill(color)
            .overlay { shape.stroke(.white, lineWidth: isSelected ? 4 : 2.5) }
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.35), radius: isSelected ? 10 : 5, y: 2)
            .frame(width: 44, height: 44) // a comfortable touch target
            .contentShape(Rectangle())
            .animation(.snappy(duration: 0.2), value: isSelected)
    }
}

#Preview {
    HStack(spacing: 24) {
        PointHandle(color: .pink, isSelected: false, isPinned: true)
        PointHandle(color: .orange, isSelected: false, isPinned: false)
        PointHandle(color: .purple, isSelected: true, isPinned: false)
    }
    .padding()
    .background(.gray)
}
