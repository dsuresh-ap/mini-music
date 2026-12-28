# Contributing

Thank you for helping. Bug reports, fixes, translations and accessibility improvements are all welcome.

## Is it a good fit?

Mini Music stays small on purpose. Before you add something, ask whether a four-year-old would miss it. These are out of
scope: a store, recommendations, shuffle, social features, ads, analytics and accounts.

For anything larger than a fix, please open an issue first, so we can agree on it before you spend time on it.

## Set up

Follow [Try it in the simulator](README.md#try-it-in-the-simulator). You don't need an Apple Developer account for most
changes.

## Make a change

- Create a branch from `main`.
- Follow the [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/), with 4-space
  indents. The project uses Swift 6 and must build without warnings.
- Keep views small, and pass them only what they show.
- Take colors from the asset catalog, and check your change in light mode, dark mode and with large text.
- Keep touch targets at 44 points or more. The main controls are much larger.
- Don't add audio, album artwork or other copyrighted material.

## Test it

```bash
xcodebuild test -project "Mini Music/Mini Music.xcodeproj" -scheme "Mini Music" -destination "platform=iOS Simulator,name=iPhone 17"
```

The tests use the demo library. If you change `MusicKitLibrarySource` or `SystemMusicEngine`, also test on a real device,
because the simulator can't reach Apple Music.

## Open a pull request

Say what changed and why, list the devices you tested on, and add screenshots if the interface changed. Keep commit
subjects short and imperative, such as `Fix scrubber on iPad`.

By contributing, you agree that your work is released under the [MIT License](LICENSE).
