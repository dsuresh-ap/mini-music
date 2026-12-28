import Foundation

/// Everything the app can show, sorted for display.
nonisolated struct LibraryContent: Equatable, Sendable {
    let songs: [LibrarySong]
    let albums: [SongCollection]
    let artists: [SongCollection]

    static let empty = LibraryContent(songs: [], albums: [], artists: [])

    init(songs: [LibrarySong], albums: [SongCollection], artists: [SongCollection]) {
        self.songs = songs.sortedByTitle()
        self.albums = albums.sortedForDisplay()
        self.artists = artists.sortedForDisplay()
    }
}

nonisolated extension [SongCollection] {
    /// Sorts by title and drops groups with nothing to play.
    fileprivate func sortedForDisplay() -> [SongCollection] {
        filter { !$0.songs.isEmpty }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}
