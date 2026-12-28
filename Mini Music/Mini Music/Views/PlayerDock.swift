import SwiftUI

/// The song that is playing, small. Tap it to open the player.
struct PlayerDock: View {
    let song: LibrarySong
    let open: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: open) {
                HStack(spacing: 14) {
                    CoverView(cover: song.cover)
                        .frame(width: 64, height: 64)
                        .clipShape(.rect(cornerRadius: 18))
                    VStack(alignment: .leading, spacing: 0) {
                        Text(song.title)
                            .font(.headline)
                        Text(song.artist)
                            .font(.callout.weight(.medium))
                            .foregroundStyle(.onDockSoft)
                    }
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.press)
            .accessibilityElement(children: .combine)
            .accessibilityHint("Opens the player")
            .accessibilityIdentifier("dock")

            PlayPauseButton(size: 64)
        }
        .foregroundStyle(.onDock)
        .padding(12)
        .background(.dock, in: .rect(cornerRadius: 32))
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .frame(maxWidth: 560)
    }
}
