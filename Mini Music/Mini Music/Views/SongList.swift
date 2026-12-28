import SwiftUI

struct SongList: View {
    let songs: [LibrarySong]

    var body: some View {
        List(songs) { song in
            SongRow(song: song, queue: songs, lead: .cover)
        }
        .songListStyle()
    }
}

/// A song that plays when tapped, followed by the rest of its list.
struct SongRow: View {
    enum Lead {
        case cover
        case number(Int)
    }

    @Environment(PlayerModel.self) private var player
    let song: LibrarySong
    let queue: [LibrarySong]
    let lead: Lead

    var body: some View {
        let isCurrent = player.song?.id == song.id
        Button {
            Task { await player.play(song, in: queue) }
        } label: {
            HStack(spacing: 16) {
                switch lead {
                case .cover:
                    CoverView(cover: song.cover)
                        .frame(width: 72, height: 72)
                        .clipShape(.rect(cornerRadius: 20))
                case .number(let number):
                    Text(number, format: .number)
                        .font(.title2.bold())
                        .foregroundStyle(.inkSoft)
                        .frame(minWidth: 44)
                        .accessibilityHidden(true)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .font(.title3.bold())
                        .lineLimit(2)
                    if case .cover = lead {
                        Text(song.artist)
                            .font(.callout.weight(.medium))
                            .foregroundStyle(.inkSoft)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if player.startingSongID == song.id {
                    ProgressView()
                        .frame(width: 36, height: 36)
                } else if isCurrent {
                    MiniFace(isAwake: player.isPlaying)
                        .frame(width: 36, height: 36)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(8)
            .padding(.trailing, 4)
            .frame(minHeight: 68)
            .background(isCurrent ? .surface : .clear, in: .rect(cornerRadius: 28))
            .contentShape(.rect)
        }
        .buttonStyle(.press)
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
        .accessibilityIdentifier("song-\(song.id)")
        .listRowInsets(EdgeInsets(top: 2, leading: 12, bottom: 2, trailing: 12))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }
}

extension View {
    /// Leaves only the rows: no separators, header spacing or background.
    func songListStyle() -> some View {
        listStyle(.plain)
            .scrollContentBackground(.hidden)
            .environment(\.defaultMinListRowHeight, 0)
    }
}
