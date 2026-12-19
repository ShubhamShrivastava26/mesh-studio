import SwiftUI

/// A lock screen with the mesh as wallpaper.
struct LockScreenSample: View {
    let document: MeshDocument

    var body: some View {
        ZStack {
            MeshView(document: document, animation: document.animation)

            VStack(spacing: 0) {
                Text("Thursday, 9 January")
                    .font(.system(size: 21, weight: .semibold))
                    .padding(.top, 70)
                Text("9:41")
                    .font(.system(size: 100, weight: .bold, design: .rounded))
                    .monospacedDigit()

                Spacer()

                notification
                    .padding(.horizontal, 14)
                    .padding(.bottom, 40)

                HStack {
                    lockButton("flashlight.off.fill")
                    Spacer()
                    lockButton("camera.fill")
                }
                .padding(.horizontal, 48)
                .padding(.bottom, 40)
            }
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.2), radius: 8)
        }
        .environment(\.colorScheme, .dark)
    }

    private var notification: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(.white.opacity(0.9))
                .frame(width: 38, height: 38)
                .overlay {
                    Image(systemName: "paintpalette.fill")
                        .foregroundStyle(.black.opacity(0.7))
                }
            VStack(alignment: .leading, spacing: 2) {
                Text("Mesh Studio").font(.system(size: 15, weight: .semibold))
                Text("Your new wallpaper is ready.").font(.system(size: 15))
            }
            Spacer()
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func lockButton(_ systemImage: String) -> some View {
        Image(systemName: systemImage)
            .font(.system(size: 22))
            .frame(width: 52, height: 52)
            .background(.ultraThinMaterial, in: Circle())
    }
}

/// An onboarding page with the mesh as its hero artwork.
struct OnboardingSample: View {
    let document: MeshDocument

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            MeshView(document: document, animation: document.animation)
                .overlay {
                    Image(systemName: "sparkles")
                        .font(.system(size: 64, weight: .medium))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.2), radius: 10)
                }
                .frame(height: 430)
                .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))

            Text("Make it yours")
                .font(.system(size: 34, weight: .bold))
            Text("Pick a few colours, bend the gradient until it feels right, and use it anywhere in your app.")
                .font(.system(size: 17))
                .foregroundStyle(.secondary)

            Spacer()

            Text("Get started")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background { MeshView(document: document) }
                .clipShape(Capsule())
            Text("Not now")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 24)
        .padding(.top, 64)
        .padding(.bottom, 36)
        .background(Color(.systemBackground))
    }
}

/// Everyday controls tinted with the mesh: a banner, buttons and a card.
struct ComponentsSample: View {
    let document: MeshDocument

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Settings")
                .font(.system(size: 34, weight: .bold))
                .padding(.top, 64)

            HStack(spacing: 14) {
                MeshView(document: document)
                    .frame(width: 60, height: 60)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("Jamie Rivera").font(.system(size: 20, weight: .semibold))
                    Text("Pro member").font(.system(size: 15)).foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text("Upgrade to Studio")
                    .font(.system(size: 22, weight: .bold))
                Text("Unlimited meshes, 6×6 grids and video export.")
                    .font(.system(size: 15))
                    .opacity(0.9)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background { MeshView(document: document, animation: document.animation) }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

            HStack(spacing: 12) {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background { MeshView(document: document) }
                    .clipShape(Capsule())
                Text("Later")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .overlay {
                        Capsule().strokeBorder(
                            LinearGradient(colors: document.colors.map(\.swiftUIColor), startPoint: .leading, endPoint: .trailing),
                            lineWidth: 2
                        )
                    }
            }

            Toggle("Animated backgrounds", isOn: .constant(true))
                .font(.system(size: 17))
                .tint(document.colors.first?.swiftUIColor)
                .padding(16)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))

            Spacer()
        }
        .padding(.horizontal, 20)
        .background(Color(.systemGroupedBackground))
    }
}
