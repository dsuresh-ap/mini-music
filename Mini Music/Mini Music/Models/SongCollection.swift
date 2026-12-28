import Foundation

/// An album or an artist: a named group of songs with a cover.
nonisolated struct SongCollection: Identifiable, Equatable, Sendable {
    enum Kind: Hashable, Sendable {
        case album
        case artist
    }

    /// Identifies a collection, and doubles as its navigation value.
    struct ID: Hashable, Sendable {
        let kind: Kind
        let rawValue: String
    }

    let id: ID
    let title: String
    /// The artist's name, for albums.
    let subtitle: String?
    let cover: Cover
    let songs: [LibrarySong]
}

nonisolated extension SongCollection {
    /// Makes an album, putting its songs in disc and track order.
    static func album(id: String, title: String, artist: String, cover: Cover, songs: [LibrarySong]) -> Self {
        let ordered = songs.sorted { lhs, rhs in
            let left = (lhs.discNumber ?? 1, lhs.trackNumber ?? .max)
            let right = (rhs.discNumber ?? 1, rhs.trackNumber ?? .max)
            return left == right
                ? lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
                : left < right
        }
        return Self(
            id: ID(kind: .album, rawValue: id),
            title: title,
            subtitle: artist,
            cover: cover.or(ordered),
            songs: ordered
        )
    }

    /// Makes an artist. Library artists often have no picture, so a song's cover stands in.
    static func artist(id: String, name: String, cover: Cover, songs: [LibrarySong]) -> Self {
        let ordered = songs.sortedByTitle()
        return Self(
            id: ID(kind: .artist, rawValue: id),
            title: name,
            subtitle: nil,
            cover: cover.or(ordered),
            songs: ordered
        )
    }
}

nonisolated extension Cover {
    /// Falls back to the first song cover that isn't a placeholder.
    fileprivate func or(_ songs: [LibrarySong]) -> Cover {
        guard self == .placeholder else { return self }
        return songs.first { $0.cover != .placeholder }?.cover ?? .placeholder
    }
}

nonisolated extension [LibrarySong] {
    func sortedByTitle() -> [LibrarySong] {
        sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}
