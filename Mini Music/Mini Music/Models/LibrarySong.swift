import Foundation
import MusicKit

/// Where a cover picture comes from.
nonisolated enum Cover: Hashable, Sendable {
    case artwork(Artwork)
    /// An image in the asset catalog. Only the demo library uses this.
    case asset(String)
    case placeholder

    init(_ artwork: Artwork?) {
        self = artwork.map(Cover.artwork) ?? .placeholder
    }
}

/// One song, reduced to what the app shows and needs to play it.
nonisolated struct LibrarySong: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let artist: String
    var discNumber: Int?
    var trackNumber: Int?
    var duration: TimeInterval?
    var cover: Cover = .placeholder
    /// The MusicKit song to hand to the player. `nil` in the demo library.
    var source: Song?
}

nonisolated extension LibrarySong {
    init(_ song: Song) {
        self.init(
            id: song.id.rawValue,
            title: song.title,
            artist: song.artistName,
            discNumber: song.discNumber,
            trackNumber: song.trackNumber,
            duration: song.duration,
            cover: Cover(song.artwork),
            source: song
        )
    }
}
