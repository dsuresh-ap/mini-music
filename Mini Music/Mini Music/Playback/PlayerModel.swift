import Foundation
import Observation

/// The player as the views see it.
@Observable
final class PlayerModel {
    private(set) var song: LibrarySong?
    private(set) var isPlaying = false
    private(set) var time: TimeInterval = 0
    private(set) var repeatMode = RepeatMode.off
    /// The song that was tapped and hasn't started yet. Other taps wait until it has.
    private(set) var startingSongID: LibrarySong.ID?
    /// Set when the player refuses, so that the app can say so.
    var hasProblem = false

    @ObservationIgnored private let engine: any PlaybackEngine

    init(engine: any PlaybackEngine) {
        self.engine = engine
    }

    /// Keeps up with the player until cancelled.
    ///
    /// Playback time has no change notifications, and music can also be controlled from the Lock
    /// Screen or the Music app, so this polls.
    func follow() async {
        while !Task.isCancelled {
            refresh()
            try? await Task.sleep(for: .milliseconds(500))
        }
    }

    func refresh() {
        guard startingSongID == nil else { return }
        let snapshot = engine.snapshot
        // There is briefly no entry between songs. Keep showing the last one.
        if let current = snapshot.song, current != song { song = current }
        if isPlaying != snapshot.isPlaying { isPlaying = snapshot.isPlaying }
        if time != snapshot.time { time = snapshot.time }
        if repeatMode != snapshot.repeatMode { repeatMode = snapshot.repeatMode }
    }

    func play(_ song: LibrarySong, in songs: [LibrarySong]) async {
        guard startingSongID == nil else { return }
        startingSongID = song.id
        await attempt { try await engine.play(songs, startingAt: song) }
        startingSongID = nil
        refresh()
    }

    func togglePlayback() async {
        if isPlaying {
            engine.pause()
        } else {
            await attempt { try await engine.resume() }
        }
        refresh()
    }

    func skipToNext() async {
        await attempt(reportingProblems: false) { try await engine.skipToNext() }
        refresh()
    }

    /// Goes back to the start of the song, or to the song before if this one has only just begun.
    func skipToPrevious() async {
        if time > 3 {
            engine.seek(to: 0)
        } else {
            await attempt(reportingProblems: false) { try await engine.skipToPrevious() }
        }
        refresh()
    }

    func seek(to newTime: TimeInterval) {
        let limit = song?.duration ?? newTime
        time = min(max(newTime, 0), limit)
        engine.seek(to: time)
    }

    func cycleRepeatMode() {
        repeatMode = repeatMode.next
        engine.setRepeatMode(repeatMode)
    }

    /// Skipping fails harmlessly at either end of the queue, so it doesn't report problems.
    private func attempt(reportingProblems: Bool = true, _ action: () async throws -> Void) async {
        do {
            try await action()
        } catch {
            #if DEBUG
            print("Playback failed: \(error)")
            #endif
            if reportingProblems { hasProblem = true }
        }
    }
}
