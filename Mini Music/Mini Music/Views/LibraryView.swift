import SwiftUI

/// The three ways to pick music. Each has its own shape, so children can tell them apart
/// before they can read: rows for songs, squares for albums, circles for artists.
enum LibrarySection: CaseIterable, Identifiable {
    case songs
    case albums
    case artists

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .songs: "Songs"
        case .albums: "Albums"
        case .artists: "Artists"
        }
    }

    var symbol: String {
        switch self {
        case .songs: "music.note"
        case .albums: "square"
        case .artists: "circle"
        }
    }
}

struct LibraryView: View {
    @Environment(LibraryModel.self) private var library
    @State private var section = LibrarySection.songs

    var body: some View {
        Group {
            switch section {
            case .songs: SongList(songs: library.content.songs)
            case .albums: CollectionGrid(collections: library.content.albums)
            case .artists: CollectionGrid(collections: library.content.artists)
            }
        }
        .refreshable { await library.load() }
        .safeAreaInset(edge: .top, spacing: 0) {
            SectionPicker(selection: $section)
        }
        .background(.ground)
        .toolbarVisibility(.hidden, for: .navigationBar)
    }
}

private struct SectionPicker: View {
    @Binding var selection: LibrarySection

    var body: some View {
        HStack(spacing: 8) {
            ForEach(LibrarySection.allCases) { section in
                let isSelected = section == selection
                Button {
                    selection = section
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: section.symbol)
                            .font(.title2.bold())
                            .frame(minHeight: 28)
                        Text(section.title)
                            .font(.headline)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, minHeight: 76)
                    .foregroundStyle(isSelected ? .onButter : .inkSoft)
                    .background(isSelected ? .butter : .clear, in: .rect(cornerRadius: 24))
                    .contentShape(.rect)
                }
                .buttonStyle(.press)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .frame(maxWidth: 560)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background(.ground)
    }
}
