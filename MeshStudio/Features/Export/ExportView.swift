import SwiftUI

/// Everything you can take away: SwiftUI code, a wallpaper image and the hex codes.
struct ExportView: View {
    let document: MeshDocument

    @Environment(\.dismiss) private var dismiss
    @State private var includesAnimation: Bool
    @State private var wallpaper: UIImage?
    @State private var toastMessage: String?

    init(document: MeshDocument) {
        self.document = document
        _includesAnimation = State(initialValue: document.animation.isEnabled)
    }

    private var code: String {
        SwiftUICodeGenerator.code(for: document, includesAnimation: includesAnimation)
    }

    var body: some View {
        NavigationStack {
            List {
                codeSection
                wallpaperSection
                coloursSection
            }
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .toast($toastMessage)
            .task { wallpaper = WallpaperRenderer.image(for: document) }
        }
    }

    // MARK: Sections

    private var codeSection: some View {
        Section {
            if document.animation.isEnabled {
                Toggle("Include animation", isOn: $includesAnimation)
            }

            ScrollView([.horizontal, .vertical]) {
                Text(code)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .padding(12)
            }
            .frame(height: 260)
            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))

            HStack {
                Button("Copy code", systemImage: "doc.on.doc") {
                    UIPasteboard.general.string = code
                    toastMessage = "Code copied"
                }
                .buttonStyle(.borderedProminent)

                Spacer()

                ShareLink(item: code) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.bordered)
            }
        } header: {
            Text("SwiftUI code")
        } footer: {
            Text("A self-contained view for iOS 18 and later. Paste it into your project and use it as a background.")
        }
    }

    private var wallpaperSection: some View {
        Section {
            HStack(spacing: 16) {
                Group {
                    if let wallpaper {
                        Image(uiImage: wallpaper)
                            .resizable()
                            .scaledToFit()
                    } else {
                        ProgressView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .frame(width: 96, height: 208)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 10) {
                    Text("Sized for this iPhone's screen, at full resolution.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    if let wallpaper {
                        let image = Image(uiImage: wallpaper)
                        ShareLink(
                            item: image,
                            preview: SharePreview(document.name, image: image)
                        ) {
                            Label("Save or share", systemImage: "photo.badge.arrow.down")
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            .padding(.vertical, 4)
        } header: {
            Text("Wallpaper")
        } footer: {
            Text("Choose Save Image in the share sheet to add it to Photos, then set it as your wallpaper.")
        }
    }

    private var coloursSection: some View {
        Section("Colours") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 10)], spacing: 10) {
                ForEach(Array(document.colors.enumerated()), id: \.offset) { _, color in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(color.swiftUIColor)
                            .frame(width: 18, height: 18)
                            .overlay { Circle().strokeBorder(.primary.opacity(0.15)) }
                        Text(color.hexString)
                            .font(.caption.monospaced())
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.vertical, 4)

            Button("Copy hex codes", systemImage: "number") {
                UIPasteboard.general.string = HexPalette.format(document.colors)
                toastMessage = "Hex codes copied"
            }
        }
    }
}

#Preview {
    ExportView(document: MeshPresets.starters[2])
}
