import Foundation

nonisolated enum RepeatMode: CaseIterable, Sendable {
    case off
    case all
    case one

    var next: RepeatMode {
        switch self {
        case .off: .all
        case .all: .one
        case .one: .off
        }
    }
}

/// What the player is doing at one moment.
nonisolated struct PlaybackSnapshot: Sendable {
    var song: LibrarySong?
    var isPlaying = false
    var time: TimeInterval = 0
    var repeatMode = RepeatMode.off
}

/// Plays music. The app uses the system player; tests and the demo use a simulated one.
protocol PlaybackEngine: AnyObject {
    var snapshot: PlaybackSnapshot { get }
    func play(_ songs: [LibrarySong], startingAt song: LibrarySong) async throws
    func resume() async throws
    func pause()
    func skipToNext() async throws
    func skipToPrevious() async throws
    func seek(to time: TimeInterval)
    func setRepeatMode(_ mode: RepeatMode)
}
