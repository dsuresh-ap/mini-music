import SwiftUI

/// Shows the library once it is available, and explains what to do until then.
struct RootView: View {
    @Environment(LibraryModel.self) private var library
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL

    var body: some View {
        ZStack {
            Color.ground.ignoresSafeArea()

            switch library.phase {
            case .welcome:
                MessageView(
                    image: .miniAwake,
                    title: "Hello, I’m Mini",
                    message: "Ask a grown-up to let me play the songs in your Apple Music library.",
                    actionTitle: "Connect Apple Music"
                ) {
                    Task { await library.requestAccess() }
                }
            case .denied:
                MessageView(
                    image: .miniAsleep,
                    title: "I can’t see your music",
                    message: "Ask a grown-up to turn on Media & Apple Music for Mini Music in Settings. Screen Time can block it too.",
                    actionTitle: "Open Settings"
                ) {
                    if let settings = URL(string: UIApplication.openSettingsURLString) { openURL(settings) }
                }
            case .loading:
                LoadingView()
            case .failed:
                MessageView(
                    image: .miniAsleep,
                    title: "Your music didn’t load",
                    message: "Check that the Music app opens on this device, then try again.",
                    actionTitle: "Try again"
                ) {
                    Task { await library.load() }
                }
            case .ready where library.content.songs.isEmpty:
                MessageView(
                    image: .miniAsleep,
                    title: "No songs yet",
                    message: "Ask a grown-up to add some songs in the Music app. They’ll show up here.",
                    actionTitle: "Look again"
                ) {
                    Task { await library.load() }
                }
            case .ready:
                MusicView()
            }
        }
        .task(id: scenePhase == .background) {
            if scenePhase != .background { await library.start() }
        }
    }
}

private struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(.miniAwake)
            Text("Finding your music")
                .font(.title2.bold())
            ProgressView()
        }
        .accessibilityElement(children: .combine)
    }
}
