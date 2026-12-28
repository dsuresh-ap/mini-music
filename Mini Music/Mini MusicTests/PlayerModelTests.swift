import Foundation
import Testing
@testable import Mini_Music

@MainActor
struct PlayerModelTests {
    /// Records what it is asked to do, and reports whatever snapshot it is given.
    private final class StubEngine: PlaybackEngine {
        struct Refusal: Error {}

        var snapshot = PlaybackSnapshot()
        var refuses = false
        var calls: [String] = []
        var whilePlaying: (() async -> Void)?

        func play(_ songs: [LibrarySong], startingAt song: LibrarySong) async throws {
            calls.append("play \(song.id)")
            await whilePlaying?()
            if refuses { throw Refusal() }
            snapshot = PlaybackSnapshot(song: song, isPlaying: true)
        }

        func resume() async throws {
            calls.append("resume")
            if refuses { throw Refusal() }
            snapshot.isPlaying = true
        }

        func pause() {
            calls.append("pause")
            snapshot.isPlaying = false
        }

        func skipToNext() async throws {
            calls.append("next")
            if refuses { throw Refusal() }
        }

        func skipToPrevious() async throws { calls.append("previous") }

        func seek(to time: TimeInterval) {
            calls.append("seek \(Int(time))")
            snapshot.time = time
        }

        func setRepeatMode(_ mode: RepeatMode) { snapshot.repeatMode = mode }
    }

    private let engine = StubEngine()
    private let songs = ["one", "two"].map {
        LibrarySong(id: $0, title: $0, artist: "Artist", duration: 100)
    }

    @Test func testTappingSongPlaysIt() async {
        let model = PlayerModel(engine: engine)
        await model.play(songs[1], in: songs)
        #expect(model.song == songs[1])
        #expect(model.isPlaying)
        #expect(model.startingSongID == nil)
    }

    @Test func testTapsWaitUntilSongHasStarted() async {
        let model = PlayerModel(engine: engine)
        engine.whilePlaying = { [songs] in
            #expect(model.startingSongID == "one")
            await model.play(songs[1], in: songs)
        }
        await model.play(songs[0], in: songs)
        #expect(engine.calls == ["play one"])
    }

    @Test func testRefusedSongReportsProblem() async {
        let model = PlayerModel(engine: engine)
        engine.refuses = true
        await model.play(songs[0], in: songs)
        #expect(model.hasProblem)
        #expect(model.song == nil)
        #expect(model.startingSongID == nil)
    }

    @Test func testSkippingPastEndIsNotAProblem() async {
        let model = PlayerModel(engine: engine)
        engine.refuses = true
        await model.skipToNext()
        #expect(!model.hasProblem)
    }

    @Test func testToggleAlternatesPauseAndPlay() async {
        let model = PlayerModel(engine: engine)
        await model.play(songs[0], in: songs)
        await model.togglePlayback()
        #expect(!model.isPlaying)
        await model.togglePlayback()
        #expect(model.isPlaying)
        #expect(engine.calls == ["play one", "pause", "resume"])
    }

    @Test(arguments: [(2.0, "previous"), (30.0, "seek 0")])
    func testBackRestartsSongUnlessItJustBegan(time: TimeInterval, expected: String) async {
        let model = PlayerModel(engine: engine)
        await model.play(songs[1], in: songs)
        engine.snapshot.time = time
        model.refresh()
        await model.skipToPrevious()
        #expect(engine.calls.last == expected)
    }

    @Test(arguments: [(40.0, 40.0), (-5.0, 0.0), (500.0, 100.0)])
    func testSeekStaysWithinSong(requested: TimeInterval, expected: TimeInterval) async {
        let model = PlayerModel(engine: engine)
        await model.play(songs[0], in: songs)
        model.seek(to: requested)
        #expect(model.time == expected)
        #expect(engine.snapshot.time == expected)
    }

    @Test func testRepeatCyclesThroughEveryMode() {
        let model = PlayerModel(engine: engine)
        let modes = (0..<3).map { _ in
            model.cycleRepeatMode()
            return engine.snapshot.repeatMode
        }
        #expect(modes == [.all, .one, .off])
    }

    @Test func testLastSongStaysWhilePlayerHasNoEntry() async {
        let model = PlayerModel(engine: engine)
        await model.play(songs[0], in: songs)
        engine.snapshot.song = nil
        model.refresh()
        #expect(model.song == songs[0])
    }
}
