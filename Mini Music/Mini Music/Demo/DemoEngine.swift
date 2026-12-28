#if DEBUG
import Foundation

/// A silent player that keeps time, for the demo library and for tests.
final class DemoEngine: PlaybackEngine {
    enum DemoError: Error {
        case endOfQueue
    }

    private var queue: [LibrarySong] = []
    private var index = 0
    private var repeatMode = RepeatMode.off
    private var elapsed: TimeInterval = 0
    /// When playback last started, or `nil` while paused.
    private var startedAt: Date?

    var snapshot: PlaybackSnapshot {
        advanceIfFinished()
        return PlaybackSnapshot(
            song: queue.indices.contains(index) ? queue[index] : nil,
            isPlaying: startedAt != nil,
            time: position,
            repeatMode: repeatMode
        )
    }

    func play(_ songs: [LibrarySong], startingAt song: LibrarySong) async throws {
        queue = songs
        start(at: songs.firstIndex(of: song) ?? 0)
    }

    func resume() async throws {
        if startedAt == nil { startedAt = .now }
    }

    func pause() {
        elapsed = position
        startedAt = nil
    }

    func skipToNext() async throws {
        if index + 1 < queue.count {
            start(at: index + 1)
        } else if repeatMode == .all {
            start(at: 0)
        } else {
            throw DemoError.endOfQueue
        }
    }

    func skipToPrevious() async throws {
        start(at: max(index - 1, 0))
    }

    func seek(to time: TimeInterval) {
        elapsed = time
        if startedAt != nil { startedAt = .now }
    }

    func setRepeatMode(_ mode: RepeatMode) {
        repeatMode = mode
    }

    private var position: TimeInterval {
        elapsed + (startedAt.map { Date.now.timeIntervalSince($0) } ?? 0)
    }

    private func start(at newIndex: Int) {
        index = newIndex
        elapsed = 0
        startedAt = .now
    }

    private func advanceIfFinished() {
        guard queue.indices.contains(index), let duration = queue[index].duration, position >= duration else { return }
        switch repeatMode {
        case .one:
            start(at: index)
        case .all:
            start(at: (index + 1) % queue.count)
        case .off where index + 1 < queue.count:
            start(at: index + 1)
        case .off:
            elapsed = 0
            startedAt = nil
        }
    }
}
#endif
