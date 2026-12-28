import Foundation
// `SystemMusicPlayer` isn't marked `Sendable`, although its shared instance is safe to await from the main actor.
@preconcurrency import MusicKit

/// Plays through the Music app, so songs carry on when Mini Music closes.
final class SystemMusicEngine: PlaybackEngine {
    enum PlaybackError: Error {
        case nothingToPlay
    }

    /// Read on demand, because touching the player before permission is granted can prompt for it.
    private var player: SystemMusicPlayer { .shared }

    /// The songs last sent to the player. Queue entries can come back with less detail than these.
    private var queue: [LibrarySong] = []

    var snapshot: PlaybackSnapshot {
        PlaybackSnapshot(
            song: player.queue.currentEntry.map(song(for:)),
            isPlaying: player.state.playbackStatus.isPlaying,
            time: player.playbackTime,
            repeatMode: RepeatMode(player.state.repeatMode)
        )
    }

    func play(_ songs: [LibrarySong], startingAt song: LibrarySong) async throws {
        guard let first = song.source else { throw PlaybackError.nothingToPlay }
        queue = songs
        player.queue = .init(for: songs.compactMap(\.source), startingAt: first)
        // Shuffle may have been left on in the Music app, which would ignore the order shown here.
        player.state.shuffleMode = .off
        try await player.play()
    }

    func resume() async throws {
        try await player.play()
    }

    func pause() {
        player.pause()
    }

    func skipToNext() async throws {
        try await player.skipToNextEntry()
    }

    func skipToPrevious() async throws {
        try await player.skipToPreviousEntry()
    }

    func seek(to time: TimeInterval) {
        player.playbackTime = time
    }

    func setRepeatMode(_ mode: RepeatMode) {
        player.state.repeatMode = switch mode {
        case .off: MusicPlayer.RepeatMode.none
        case .all: .all
        case .one: .one
        }
    }

    private func song(for entry: MusicPlayer.Queue.Entry) -> LibrarySong {
        let id = entry.item?.id.rawValue
        // The player may swap a library ID for a catalog one, so fall back to matching by name.
        if let known = queue.first(where: { $0.id == id })
            ?? queue.first(where: { $0.title == entry.title && $0.artist == entry.subtitle }) {
            return known
        }
        if case .song(let song) = entry.item {
            return LibrarySong(song)
        }
        return LibrarySong(
            id: id ?? entry.id,
            title: entry.title,
            artist: entry.subtitle ?? "",
            cover: Cover(entry.artwork)
        )
    }
}

private extension MusicPlayer.PlaybackStatus {
    var isPlaying: Bool {
        switch self {
        case .playing, .seekingForward, .seekingBackward: true
        default: false
        }
    }
}

private extension RepeatMode {
    init(_ mode: MusicPlayer.RepeatMode?) {
        self = switch mode {
        case .all: .all
        case .one: .one
        default: .off
        }
    }
}
