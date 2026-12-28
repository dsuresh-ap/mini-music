import SwiftUI

/// The songs on an album or by an artist.
struct CollectionView: View {
    @Environment(LibraryModel.self) private var library
    @Environment(PlayerModel.self) private var player
    let id: SongCollection.ID

    var body: some View {
        if let collection = library.collection(id) {
            List {
                CollectionHeader(collection: collection) {
                    guard let first = collection.songs.first else { return }
                    Task { await player.play(first, in: collection.songs) }
                }
                .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 12, trailing: 20))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

                ForEach(collection.songs.enumerated(), id: \.element.id) { index, song in
                    SongRow(
                        song: song,
                        queue: collection.songs,
                        lead: id.kind == .album ? .number(index + 1) : .cover
                    )
                }
            }
            .songListStyle()
            .background(.ground)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        } else {
            // The music was removed while this screen was open.
            ContentUnavailableView("This music is gone", systemImage: "music.note")
                .background(.ground)
        }
    }
}

private struct CollectionHeader: View {
    let collection: SongCollection
    let play: () -> Void

    var body: some View {
        let isArtist = collection.id.kind == .artist
        VStack(spacing: 20) {
            HStack(spacing: 20) {
                CoverView(cover: collection.cover)
                    .clipShape(isArtist ? AnyShape(.circle) : AnyShape(.rect(cornerRadius: 32)))
                    .frame(width: 140, height: 140)
                VStack(alignment: .leading, spacing: 4) {
                    Text(collection.title)
                        .font(.title.bold())
                        .lineLimit(4)
                        .minimumScaleFactor(0.7)
                        .accessibilityAddTraits(.isHeader)
                    if let subtitle = collection.subtitle {
                        Text(subtitle)
                            .font(.headline)
                            .foregroundStyle(.inkSoft)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button(action: play) {
                Label(isArtist ? "Play songs" : "Play album", systemImage: "play.fill")
            }
            .buttonStyle(.wide)
        }
    }
}
