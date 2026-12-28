#if DEBUG
import Foundation
import MusicKit

/// A made-up library, for previews, UI tests and the simulator, which has no Apple Music.
///
/// Turn it on with the `--demo-library` launch argument.
struct DemoLibrarySource: LibrarySource {
    var authorizationStatus = MusicAuthorization.Status.authorized

    func requestAuthorization() async -> MusicAuthorization.Status { .authorized }

    func load() async throws -> LibraryContent { .demo }
}

extension LibraryContent {
    static let demo: LibraryContent = {
        let albums = [
            demoAlbum("Bath Time Sea", by: "The Paper Boats", cover: "CoverBoat", songs: [
                "Rubber Duck Bay", "Sail Away Sam", "Soap Bubble Moon", "Tug, Tug, Tug", "Wrinkly Fingers"
            ]),
            demoAlbum("Big Blue", by: "The Paper Boats", cover: "CoverWhale", songs: [
                "Whale Says Hello", "Down Where It’s Quiet", "Barnacle Waltz"
            ]),
            demoAlbum("Goodnight Hill", by: "Nora Finch", cover: "CoverMoon", songs: [
                "Goodnight Hill", "Lamp Off, Stars On", "The Long Yawn"
            ]),
            demoAlbum("Little Red Bird", by: "Nora Finch", cover: "CoverBird", songs: [
                "The Red Bird Song", "Branch to Branch"
            ]),
            demoAlbum("Lunchbox Songs", by: "Otis & Pear", cover: "CoverPear", songs: [
                "A Pear for Otis", "Crusts", "Half a Sandwich"
            ]),
            demoAlbum("Puddle Shoes", by: "Otis & Pear", cover: "CoverRain", songs: [
                "Puddle Shoes", "Umbrella for Two"
            ]),
            demoAlbum("Slow Trains", by: "Little Harbor", cover: "CoverTrain", songs: [
                "Eight Little Engines", "Tunnel Echo", "Window Seat"
            ]),
            demoAlbum("Over the Hills", by: "Wren Valley", cover: "CoverHills", songs: [
                "Grass Whistle", "One More Hill"
            ])
        ]
        let songs = albums.flatMap(\.songs)
        let artists = Dictionary(grouping: songs, by: \.artist).map { name, songs in
            SongCollection.artist(id: name, name: name, cover: .placeholder, songs: songs)
        }
        return LibraryContent(songs: songs, albums: albums, artists: artists)
    }()

    private static func demoAlbum(
        _ title: String,
        by artist: String,
        cover: String,
        songs: [String]
    ) -> SongCollection {
        let songs = songs.enumerated().map { index, song in
            LibrarySong(
                id: song,
                title: song,
                artist: artist,
                trackNumber: index + 1,
                duration: 164 + Double(index) * 13,
                cover: .asset(cover)
            )
        }
        return .album(id: title, title: title, artist: artist, cover: .asset(cover), songs: songs)
    }
}
#endif
