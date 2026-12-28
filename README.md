<p align="center">
  <img src="docs/icon.png" width="128" alt="Mini Music app icon: a smiling yellow music note">
</p>

<h1 align="center">Mini Music</h1>

<p align="center">A calm music player for children. It plays the songs in your Apple Music library and does nothing else.</p>

<p align="center">
  <img src="docs/songs.png" width="22%" alt="Songs, as a list with large covers">
  <img src="docs/albums.png" width="22%" alt="Albums, as square covers">
  <img src="docs/artists.png" width="22%" alt="Artists, as round covers">
  <img src="docs/player.png" width="22%" alt="The player, with large controls">
</p>

The Music app is made for adults: it has a store, recommendations, radio, search and lyrics. Mini Music shows a
child the music you have already chosen for them.

- **Three ways to pick.** Songs are rows, albums are squares and artists are circles, so children who can't read yet can
  tell them apart.
- **A few large controls.** Play, pause, next, back, repeat, and a song position to drag. There is no shuffle.
- **Quiet by design.** Muted colors, almost no animation, no ads, no accounts and no tracking.
- **Mini.** The note is awake while music plays and asleep while it is paused.

## Requirements

- iOS or iPadOS 26 or later
- Xcode 26 or later
- An Apple Music library on the device
- An Apple Developer account, to run it on a device

## Try it in the simulator

The simulator has no Apple Music, so the app includes a small made-up library for development.

1. Clone the repository and open `Mini Music/Mini Music.xcodeproj`.
2. Choose **Product › Scheme › Edit Scheme › Run › Arguments** and turn on `--demo-library`.
3. Run on any iPhone or iPad simulator. No signing is needed.

Add `--demo-welcome` as well to see the first-launch screen.

## Run it on your device

1. Copy the settings template. Git ignores the copy, so your details stay private.

   ```bash
   cp "Mini Music/Config/DeveloperOverrides.xcconfig.example" "Mini Music/Config/DeveloperOverrides.xcconfig"
   ```

2. In the copy, set your bundle identifier and your Apple Developer team ID.
3. In the [Apple Developer portal](https://developer.apple.com/account/resources/identifiers/list), open the App ID with
   that bundle identifier. Under **App Services**, turn on **MusicKit**.
4. Turn off `--demo-library` if you turned it on, then run on your device and allow access to Apple Music.

MusicKit is an App ID service, not an entitlement, so there is no entitlements file or token to manage.

## How it works

| Folder | What's in it |
| --- | --- |
| `App` | The entry point, which connects the parts below |
| `Models` | Plain values for songs, albums and artists |
| `Library` | Permission and loading, through `MusicLibraryRequest` |
| `Playback` | The player model, and the engine that drives `SystemMusicPlayer` |
| `Views` | The SwiftUI screens |
| `Demo` | The made-up library and silent player. Debug builds only |

Music plays through the system player, so it keeps going when Mini Music closes, and it appears on the Lock Screen and in
the Music app.

## Privacy

Mini Music collects nothing and makes no network requests of its own. MusicKit handles all access to your library.

## Parental controls and music videos

- **Parental controls.** If the app isn't allowed to use Apple Music, it asks for a grown-up and mentions Screen Time. Songs play
  through Apple's system player, and the app shows a gentle message if a song is refused. It doesn't hide songs marked
  explicit: they are listed if they are in the library. Apple doesn't document how the explicit music setting applies to
  apps like this one, so check it on your child's device.
- **Music videos.** MusicKit has no view for showing Apple Music videos inside another app. The alternative is to switch to
  the Music app to play them, which is what Mini Music exists to avoid, so it lists songs only.

## Contributing

Contributions are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE). Apple Music is a trademark of Apple Inc. This project isn't affiliated with Apple.
