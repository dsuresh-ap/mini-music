import SwiftUI

/// The full player: a big cover, the song position, and a few large controls.
struct PlayerView: View {
    @Environment(PlayerModel.self) private var player
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        GeometryReader { proxy in
            let isWide = proxy.size.width > proxy.size.height
            let layout = isWide
                ? AnyLayout(HStackLayout(spacing: 48))
                : AnyLayout(VStackLayout(spacing: 20))
            let coverSize = isWide
                ? min(proxy.size.width * 0.4, proxy.size.height * 0.7)
                : min(proxy.size.width - 80, proxy.size.height * (dynamicTypeSize.isAccessibilitySize ? 0.2 : 0.4))

            ScrollView {
                layout {
                    if let song = player.song {
                        CoverView(cover: song.cover)
                            .frame(width: coverSize, height: coverSize)
                            .clipShape(.rect(cornerRadius: 44))
                            .accessibilityHidden(true)

                        VStack(spacing: 20) {
                            SongTitle(song: song)
                            SongScrubber(duration: song.duration)
                            PlaybackControls()
                            RepeatButton()
                        }
                        .frame(maxWidth: 440)
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, minHeight: max(proxy.size.height - CloseBar.height, 0))
            }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .top, spacing: 0) { CloseBar() }
        }
        .background(.ground)
    }
}

private struct CloseBar: View {
    static let height: CGFloat = 68

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "chevron.down")
                .font(.system(size: 22, weight: .bold))
                .frame(width: 52, height: 52)
                .background(.surface, in: .circle)
        }
        .buttonStyle(.press)
        .accessibilityLabel("Close player")
        .accessibilityIdentifier("closePlayer")
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .frame(height: Self.height)
    }
}

private struct SongTitle: View {
    let song: LibrarySong

    var body: some View {
        VStack(spacing: 2) {
            Text(song.title)
                .font(.title.bold())
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("playerTitle")
            Text(song.artist)
                .font(.title3.weight(.medium))
                .foregroundStyle(.inkSoft)
                .lineLimit(1)
        }
        .multilineTextAlignment(.center)
    }
}

private struct PlaybackControls: View {
    @Environment(PlayerModel.self) private var player

    var body: some View {
        HStack {
            SkipButton(title: "Back", symbol: "backward.fill") { await player.skipToPrevious() }
            Spacer()
            PlayPauseButton(size: 108)
                .accessibilityIdentifier("playPause")
            Spacer()
            SkipButton(title: "Next", symbol: "forward.fill") { await player.skipToNext() }
        }
        .environment(\.layoutDirection, .leftToRight)
    }
}

private struct SkipButton: View {
    let title: LocalizedStringKey
    let symbol: String
    let action: () async -> Void

    var body: some View {
        Button {
            Task { await action() }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 30, weight: .bold))
                .frame(width: 76, height: 76)
                .background(.surface, in: .circle)
        }
        .buttonStyle(.press)
        .accessibilityLabel(title)
    }
}

private struct RepeatButton: View {
    @Environment(PlayerModel.self) private var player

    var body: some View {
        let mode = player.repeatMode
        Button {
            player.cycleRepeatMode()
        } label: {
            Label(mode.title, systemImage: mode == .one ? "repeat.1" : "repeat")
                .font(.headline)
                .padding(.horizontal, 22)
                .frame(minHeight: 52)
                .foregroundStyle(mode == .off ? .inkSoft : .onButter)
                .background(mode == .off ? .surface : .butter, in: .capsule)
        }
        .buttonStyle(.press)
        .accessibilityIdentifier("repeat")
    }
}

private extension RepeatMode {
    var title: LocalizedStringKey {
        switch self {
        case .off: "Repeat off"
        case .all: "Repeat all"
        case .one: "Repeat song"
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var player = PlayerModel(engine: DemoEngine())
    PlayerView()
        .environment(player)
        .fontDesign(.rounded)
        .task {
            let songs = LibraryContent.demo.songs
            await player.play(songs[0], in: songs)
            await player.follow()
        }
}
#endif
