import SwiftUI

/// The mesh behind real-looking screens, in light and dark mode.
struct PreviewScreen: View {
    enum Sample: String, CaseIterable, Identifiable {
        case lockScreen = "Lock Screen"
        case onboarding = "Onboarding"
        case components = "Controls"
        var id: Self { self }
    }

    let document: MeshDocument

    @State private var sample: Sample = .lockScreen
    @State private var isDark = false

    var body: some View {
        VStack(spacing: 20) {
            Picker("Sample screen", selection: $sample) {
                ForEach(Sample.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            TabView(selection: $sample) {
                ForEach(Sample.allCases) { sample in
                    PhoneFrame { screen(for: sample) }
                        .environment(\.colorScheme, isDark ? .dark : .light)
                        .padding(.horizontal, 32)
                        .padding(.bottom, 24)
                        .tag(sample)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .padding(.top, 8)
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Preview")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(isDark ? "Light mode" : "Dark mode", systemImage: isDark ? "sun.max" : "moon") {
                    withAnimation(.smooth) { isDark.toggle() }
                }
            }
        }
    }

    @ViewBuilder
    private func screen(for sample: Sample) -> some View {
        switch sample {
        case .lockScreen: LockScreenSample(document: document)
        case .onboarding: OnboardingSample(document: document)
        case .components: ComponentsSample(document: document)
        }
    }
}

#Preview {
    NavigationStack {
        PreviewScreen(document: MeshPresets.starters[3])
    }
}
