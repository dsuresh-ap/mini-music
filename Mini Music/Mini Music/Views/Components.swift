import MusicKit
import SwiftUI

/// A square cover that fills the width it is given.
struct CoverView: View {
    let cover: Cover

    var body: some View {
        Color.path
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                switch cover {
                case .artwork(let artwork):
                    GeometryReader { proxy in
                        ArtworkImage(artwork, width: proxy.size.width, height: proxy.size.height)
                    }
                case .asset(let name):
                    Image(name)
                        .resizable()
                case .placeholder:
                    Image(.miniAsleep)
                        .resizable()
                        .scaledToFit()
                        .padding(8)
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

/// Mini's face: awake while music plays, asleep while it doesn't.
struct MiniFace: View {
    let isAwake: Bool

    var body: some View {
        Image(isAwake ? .miniFaceAwake : .miniFaceAsleep)
            .resizable()
            .accessibilityHidden(true)
    }
}

struct PlayPauseButton: View {
    @Environment(PlayerModel.self) private var player
    let size: CGFloat

    var body: some View {
        Button {
            Task { await player.togglePlayback() }
        } label: {
            Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(.onButter)
                .frame(width: size, height: size)
                .background(.butter, in: .circle)
        }
        .buttonStyle(.press)
        .accessibilityLabel(player.isPlaying ? "Pause" : "Play")
    }
}

/// Shrinks slightly under a finger. This is the only decoration buttons get.
struct PressButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// The one main action on a screen.
struct WideButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.bold())
            .foregroundStyle(.onButter)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, minHeight: 68)
            .background(.butter, in: .capsule)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

extension ButtonStyle where Self == PressButtonStyle {
    static var press: PressButtonStyle { .init() }
}

extension ButtonStyle where Self == WideButtonStyle {
    static var wide: WideButtonStyle { .init() }
}
