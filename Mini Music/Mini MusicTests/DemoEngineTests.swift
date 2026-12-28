import Testing
@testable import Mini_Music

@MainActor
struct DemoEngineTests {
    private let songs = ["one", "two"].map {
        LibrarySong(id: $0, title: $0, artist: "Artist", duration: 100)
    }

    @Test(arguments: [(RepeatMode.off, "two", false), (.all, "one", true), (.one, "two", true)])
    func testFinishingLastSongHonorsRepeatMode(mode: RepeatMode, song: String, isPlaying: Bool) async throws {
        let engine = DemoEngine()
        try await engine.play(songs, startingAt: songs[1])
        engine.setRepeatMode(mode)
        engine.seek(to: 100)
        let snapshot = engine.snapshot
        #expect(snapshot.song?.id == song)
        #expect(snapshot.isPlaying == isPlaying)
        #expect(snapshot.time < 1)
    }
}
