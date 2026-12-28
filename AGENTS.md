# Repository Guidelines

## Project Goals & Experience
Mini Music is a SwiftUI player for kids. It shows the user's whole Apple Music library by song, album or artist, and never ships its own catalog. It must stay simple and calm: muted colors, large targets, almost no motion. The controls are play, pause, next, back, scrubbing and repeat; don't add shuffle, search, a store or recommendations.

Tapping a song queues the list it is in through `SystemMusicPlayer.shared`. Other taps are ignored until playback starts.

## Project Structure & Module Organization
The Xcode project lives under `Mini Music/` and defines three targets: the app (`Mini Music`), unit tests (`Mini MusicTests`) and UI tests (`Mini MusicUITests`). In the app folder:
- `App`: the entry point, which picks the real or demo library and player.
- `Models`: `Sendable` values (`LibrarySong`, `SongCollection`, `LibraryContent`).
- `Library`: `LibraryModel` and `LibrarySource`, which wraps MusicKit library requests.
- `Playback`: `PlayerModel` and `PlaybackEngine`, which wraps `SystemMusicPlayer`.
- `Views`: SwiftUI screens and shared components.
- `Demo`: a made-up library and silent player for the simulator and tests (`#if DEBUG`). Its covers are in `Preview Content`, which Xcode leaves out of archives.

Colors and Mini, the character, live in `Assets.xcassets`. The app icon is `AppIcon.icon`; edit it with Icon Composer. Keep audio and real album artwork out of the repo.

## Libraries
This app targets iOS 26. This app uses Apple's SwiftUI and MusicKit library. Use context7 to reference any related docs.

## Build, Test, and Development Commands
Open the project in Xcode with `xed Mini\ Music/Mini\ Music.xcodeproj`.

The simulator has no Apple Music. Pass `--demo-library` to run with made-up music, and also `--demo-welcome` for the first-launch screen.

Test with `xcodebuild test -project "Mini Music/Mini Music.xcodeproj" -scheme "Mini Music" -destination "platform=iOS Simulator,name=iPhone 17"`.

## Coding Style & Naming Conventions
Follow Swift API Design Guidelines: PascalCase types (`SongRow`), camelCase properties and methods, and 4-space indents. Keep SwiftUI views small and composable; extract sections into their own `View` types rather than computed properties. The project uses Swift 6 with `MainActor` as the default isolation: mark plain values `nonisolated`, and use `@Observable` models rather than `ObservableObject`. Only `Library` and `Playback` should call MusicKit.

## Testing Guidelines
Unit tests rely on the Swift Testing module (`import Testing`); name files `<Feature>Tests.swift` and test functions as `test<Scenario>()`. UI tests remain in XCTest—put critical navigation flows in `MiniMusicUITests.swift` and keep launch-performance checkpoints alongside behavior tests.

## Commit & Pull Request Guidelines
Git history favors short, imperative subjects (e.g., `Init app`), so keep messages under ~55 characters. Each PR should describe the feature or fix, list simulator/device targets tested, and include screenshots whenever the UI changes. Link related issues, note new entitlements or capabilities, and call out manual test steps so reviewers can reproduce MusicKit flows quickly.

## Security & Configuration Tips
Never commit MusicKit tokens or user credentials; manage them via Xcode Signing & Capabilities and the Apple Developer portal. If you must log errors, prefer `print` behind `#if DEBUG` so playback state stays private in release builds.

## MCPs

Always use context7 when I need code generation, setup or configuration steps, or
library/API documentation. This means you should automatically use the Context7 MCP
tools to resolve library id and get library docs without me having to explicitly ask.
