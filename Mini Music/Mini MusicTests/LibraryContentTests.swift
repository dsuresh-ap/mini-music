import Testing
@testable import Mini_Music

@MainActor
struct LibraryContentTests {
    private func song(_ title: String, disc: Int? = nil, track: Int? = nil, cover: Cover = .placeholder) -> LibrarySong {
        LibrarySong(id: title, title: title, artist: "Artist", discNumber: disc, trackNumber: track, cover: cover)
    }

    @Test func testAlbumSongsFollowDiscAndTrackOrder() {
        let album = SongCollection.album(id: "1", title: "Album", artist: "Artist", cover: .placeholder, songs: [
            song("Bonus"),
            song("Third", disc: 2, track: 1),
            song("Second", disc: 1, track: 10),
            song("First", track: 2)
        ])
        #expect(album.songs.map(\.title) == ["First", "Second", "Bonus", "Third"])
    }

    @Test func testArtistWithoutPictureBorrowsSongCover() {
        let songs = [song("A"), song("B", cover: .asset("CoverB"))]
        #expect(SongCollection.artist(id: "1", name: "Artist", cover: .placeholder, songs: songs).cover == .asset("CoverB"))
        #expect(SongCollection.artist(id: "1", name: "Artist", cover: .asset("Own"), songs: songs).cover == .asset("Own"))
    }

    @Test func testLibrarySortsNaturallyAndDropsEmptyCollections() {
        let content = LibraryContent(
            songs: [song("Song 10"), song("apple"), song("Song 2")],
            albums: [
                .album(id: "2", title: "Zebra", artist: "", cover: .placeholder, songs: [song("A")]),
                .album(id: "1", title: "Ant", artist: "", cover: .placeholder, songs: [song("A")]),
                .album(id: "3", title: "Empty", artist: "", cover: .placeholder, songs: [])
            ],
            artists: []
        )
        #expect(content.songs.map(\.title) == ["apple", "Song 2", "Song 10"])
        #expect(content.albums.map(\.title) == ["Ant", "Zebra"])
    }
}
