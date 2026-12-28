import MusicKit
import SwiftUI

@main
struct MiniMusicApp: App {
    @State private var library: LibraryModel
    @State private var player: PlayerModel

    init() {
        var source: any LibrarySource = MusicKitLibrarySource()
        var engine: any PlaybackEngine = SystemMusicEngine()
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("--demo-library") {
            let isNewUser = arguments.contains("--demo-welcome")
            source = DemoLibrarySource(authorizationStatus: isNewUser ? .notDetermined : .authorized)
            engine = DemoEngine()
        }
        #endif
        _library = State(initialValue: LibraryModel(source: source))
        _player = State(initialValue: PlayerModel(engine: engine))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(library)
                .environment(player)
                .fontDesign(.rounded)
                .foregroundStyle(.ink)
        }
    }
}
