import SwiftUI

/// Mini walks along the song. Drag anywhere on the path to move.
struct SongScrubber: View {
    private static let faceSize: CGFloat = 52

    @Environment(PlayerModel.self) private var player
    /// Where the finger is, while dragging.
    @State private var dragTime: TimeInterval?
    let duration: TimeInterval?

    var body: some View {
        let length = max(duration ?? 0, 1)
        let time = min(dragTime ?? player.time, length)

        VStack(spacing: 4) {
            GeometryReader { proxy in
                let travel = max(proxy.size.width - Self.faceSize, 1)
                let offset = travel * time / length

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.path)
                        .frame(height: 14)
                    Capsule()
                        .fill(.inkSoft)
                        .frame(width: offset + Self.faceSize / 2, height: 14)
                    MiniFace(isAwake: player.isPlaying)
                        .frame(width: Self.faceSize, height: Self.faceSize)
                        .offset(x: offset)
                }
                .contentShape(.rect)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let fraction = (value.location.x - Self.faceSize / 2) / travel
                            dragTime = min(max(fraction, 0), 1) * length
                        }
                        .onEnded { _ in
                            if let dragTime { player.seek(to: dragTime) }
                            dragTime = nil
                        }
                )
            }
            .frame(height: Self.faceSize)

            HStack {
                Text(Self.format(time))
                Spacer()
                if let duration { Text(Self.format(duration)) }
            }
            .font(.callout.bold())
            .monospacedDigit()
            .foregroundStyle(.inkSoft)
        }
        // Songs run left to right in every language.
        .environment(\.layoutDirection, .leftToRight)
        .disabled(duration == nil)
        .accessibilityElement()
        .accessibilityLabel("Song position")
        .accessibilityValue(Self.format(time))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: player.seek(to: player.time + 10)
            case .decrement: player.seek(to: player.time - 10)
            @unknown default: break
            }
        }
        .accessibilityIdentifier("scrubber")
    }

    private static func format(_ time: TimeInterval) -> String {
        Duration.seconds(time).formatted(.time(pattern: .minuteSecond))
    }
}
