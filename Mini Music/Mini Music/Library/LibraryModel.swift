import Foundation
import MusicKit
import Observation

/// Tracks permission and holds the loaded library.
@Observable
final class LibraryModel {
    enum Phase: Equatable {
        /// Nobody has been asked for access yet.
        case welcome
        /// Access was refused, or is restricted on this device.
        case denied
        case loading
        case ready
        case failed
    }

    private(set) var phase: Phase
    private(set) var content = LibraryContent.empty

    @ObservationIgnored private let source: any LibrarySource
    @ObservationIgnored private var isLoading = false

    init(source: any LibrarySource) {
        self.source = source
        phase = switch source.authorizationStatus {
        case .notDetermined: .welcome
        case .authorized: .loading
        default: .denied
        }
    }

    /// Loads the library if access is already granted. Call this each time the app comes to the front,
    /// to pick up permission granted in Settings and songs added in the Music app.
    func start() async {
        switch source.authorizationStatus {
        case .authorized:
            await load()
        case .notDetermined:
            phase = .welcome
        default:
            phase = .denied
        }
    }

    func requestAccess() async {
        if await source.requestAuthorization() == .authorized {
            await load()
        } else {
            phase = .denied
        }
    }

    /// Loads the library. Music that is already on screen stays there during a reload.
    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        if phase != .ready { phase = .loading }
        do {
            let newContent = try await source.load()
            if newContent != content { content = newContent }
            phase = .ready
        } catch {
            #if DEBUG
            print("Library failed to load: \(error)")
            #endif
            // Cancelled means the app went to the background. It loads again when it comes back.
            if phase != .ready, !Task.isCancelled { phase = .failed }
        }
    }

    func collection(_ id: SongCollection.ID) -> SongCollection? {
        let collections = id.kind == .album ? content.albums : content.artists
        return collections.first { $0.id == id }
    }
}
