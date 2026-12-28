import SwiftUI

/// The library, with whatever is playing kept at the bottom of every screen.
struct MusicView: View {
    @Environment(PlayerModel.self) private var player
    @Environment(\.scenePhase) private var scenePhase
    @Namespace private var namespace
    @State private var isPlayerOpen = false

    var body: some View {
        @Bindable var player = player

        NavigationStack {
            LibraryView()
                .navigationDestination(for: SongCollection.ID.self) { id in
                    CollectionView(id: id)
                }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let song = player.song {
                PlayerDock(song: song) { isPlayerOpen = true }
                    .matchedTransitionSource(id: "player", in: namespace)
                    .padding(.horizontal, 12)
                    .padding(.top, 24)
                    .padding(.bottom, 8)
                    .frame(maxWidth: .infinity)
                    .background {
                        // Fades the list out, so that nothing shows around the dock.
                        LinearGradient(
                            stops: [.init(color: .ground.opacity(0), location: 0), .init(color: .ground, location: 0.5)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                    }
            }
        }
        .fullScreenCover(isPresented: $isPlayerOpen) {
            PlayerView()
                .navigationTransition(.zoom(sourceID: "player", in: namespace))
        }
        .alert("This song can’t play right now", isPresented: $player.hasProblem) {
            Button("OK") {}
        } message: {
            Text("Ask a grown-up to check the internet and Apple Music.")
        }
        .sensoryFeedback(.selection, trigger: player.startingSongID) { _, new in new != nil }
        .task(id: scenePhase) {
            if scenePhase == .active { await player.follow() }
        }
    }
}
