import MusicKit
import Testing
@testable import Mini_Music

@MainActor
struct LibraryModelTests {
    private struct LoadError: Error {}

    private final class StubSource: LibrarySource {
        var authorizationStatus: MusicAuthorization.Status
        var answer = MusicAuthorization.Status.authorized
        var result: Result<LibraryContent, any Error> = .success(.demo)

        init(_ status: MusicAuthorization.Status) {
            authorizationStatus = status
        }

        func requestAuthorization() async -> MusicAuthorization.Status {
            authorizationStatus = answer
            return answer
        }

        func load() async throws -> LibraryContent { try result.get() }
    }

    @Test func testNewUserIsWelcomedBeforeBeingAsked() async {
        let model = LibraryModel(source: StubSource(.notDetermined))
        await model.start()
        #expect(model.phase == .welcome)
    }

    @Test func testAuthorizedLibraryLoads() async {
        let model = LibraryModel(source: StubSource(.authorized))
        #expect(model.phase == .loading)
        await model.start()
        #expect(model.phase == .ready)
        #expect(model.content == .demo)
    }

    @Test func testGrantingAccessLoadsLibrary() async {
        let model = LibraryModel(source: StubSource(.notDetermined))
        await model.requestAccess()
        #expect(model.phase == .ready)
    }

    @Test(arguments: [MusicAuthorization.Status.denied, .restricted])
    func testRefusedAccessIsExplained(status: MusicAuthorization.Status) async {
        let source = StubSource(.notDetermined)
        source.answer = status
        let model = LibraryModel(source: source)
        await model.requestAccess()
        #expect(model.phase == .denied)
    }

    @Test func testAccessGrantedInSettingsIsNoticed() async {
        let source = StubSource(.denied)
        let model = LibraryModel(source: source)
        source.authorizationStatus = .authorized
        await model.start()
        #expect(model.phase == .ready)
    }

    @Test func testFailedLoadCanBeRetried() async {
        let source = StubSource(.authorized)
        source.result = .failure(LoadError())
        let model = LibraryModel(source: source)
        await model.start()
        #expect(model.phase == .failed)

        source.result = .success(.demo)
        await model.load()
        #expect(model.phase == .ready)
    }

    @Test func testFailedReloadKeepsMusicOnScreen() async {
        let source = StubSource(.authorized)
        let model = LibraryModel(source: source)
        await model.start()
        source.result = .failure(LoadError())
        await model.load()
        #expect(model.phase == .ready)
        #expect(model.content == .demo)
    }

    @Test func testReturningToAppPicksUpNewSongs() async {
        let source = StubSource(.authorized)
        source.result = .success(.empty)
        let model = LibraryModel(source: source)
        await model.start()
        #expect(model.content.songs.isEmpty)

        source.result = .success(.demo)
        await model.start()
        #expect(model.content == .demo)
    }

    @Test func testInterruptedLoadIsNotAFailure() async {
        let source = StubSource(.authorized)
        source.result = .failure(CancellationError())
        let model = LibraryModel(source: source)
        let task = Task { await model.start() }
        task.cancel()
        await task.value
        #expect(model.phase == .loading)
    }

    @Test func testCollectionsAreFoundByID() async throws {
        let model = LibraryModel(source: StubSource(.authorized))
        await model.start()
        let album = try #require(model.content.albums.first)
        #expect(model.collection(album.id) == album)
        #expect(model.collection(.init(kind: .artist, rawValue: "Nobody")) == nil)
    }
}
