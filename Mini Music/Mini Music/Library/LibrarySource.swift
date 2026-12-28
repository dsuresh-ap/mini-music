import MusicKit

/// Loads the music library. The app uses MusicKit; tests and the demo supply their own.
protocol LibrarySource {
    var authorizationStatus: MusicAuthorization.Status { get }
    func requestAuthorization() async -> MusicAuthorization.Status
    func load() async throws -> LibraryContent
}

struct MusicKitLibrarySource: LibrarySource {
    var authorizationStatus: MusicAuthorization.Status {
        MusicAuthorization.currentStatus
    }

    func requestAuthorization() async -> MusicAuthorization.Status {
        await MusicAuthorization.request()
    }

    @concurrent
    func load() async throws -> LibraryContent {
        async let songs = Self.songs()
        async let albums = Self.albums()
        async let artists = Self.artists()
        return try await LibraryContent(songs: songs, albums: albums, artists: artists)
    }

    private nonisolated static func songs() async throws -> [LibrarySong] {
        try await allItems(in: MusicLibraryRequest<Song>().response().items).map(LibrarySong.init)
    }

    private nonisolated static func albums() async throws -> [SongCollection] {
        let sections = try await MusicLibrarySectionedRequest<Album, Song>().response().sections
        var albums: [SongCollection] = []
        for section in sections {
            albums.append(.album(
                id: section.id.rawValue,
                title: section.title,
                artist: section.artistName,
                cover: Cover(section.artwork),
                songs: try await allItems(in: section.items).map(LibrarySong.init)
            ))
        }
        return albums
    }

    private nonisolated static func artists() async throws -> [SongCollection] {
        let sections = try await MusicLibrarySectionedRequest<Artist, Song>().response().sections
        var artists: [SongCollection] = []
        for section in sections {
            artists.append(.artist(
                id: section.id.rawValue,
                name: section.name,
                cover: Cover(section.artwork),
                songs: try await allItems(in: section.items).map(LibrarySong.init)
            ))
        }
        return artists
    }

    /// Follows `nextBatch` so that large libraries load completely.
    private nonisolated static func allItems(in firstBatch: MusicItemCollection<Song>) async throws -> [Song] {
        var items = Array(firstBatch)
        var batch = firstBatch
        while batch.hasNextBatch, let next = try await batch.nextBatch() {
            items += next
            batch = next
        }
        return items
    }
}
