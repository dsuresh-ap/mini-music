import SwiftUI

/// Large covers for albums or artists.
struct CollectionGrid: View {
    let collections: [SongCollection]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150, maximum: 240), spacing: 20, alignment: .top)], spacing: 20) {
                ForEach(collections) { collection in
                    NavigationLink(value: collection.id) {
                        CollectionTile(collection: collection)
                    }
                    .buttonStyle(.press)
                    .accessibilityIdentifier("collection-\(collection.title)")
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
    }
}

private struct CollectionTile: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let collection: SongCollection

    var body: some View {
        let isArtist = collection.id.kind == .artist
        VStack(alignment: isArtist ? .center : .leading, spacing: 8) {
            CoverView(cover: collection.cover)
                .clipShape(isArtist ? AnyShape(.circle) : AnyShape(.rect(cornerRadius: 28)))

            VStack(alignment: isArtist ? .center : .leading, spacing: 0) {
                Text(collection.title)
                    .font(.headline)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
                if let subtitle = collection.subtitle {
                    Text(subtitle)
                        .font(.callout.weight(.medium))
                        .foregroundStyle(.inkSoft)
                        .lineLimit(1)
                }
            }
            .multilineTextAlignment(isArtist ? .center : .leading)
        }
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}
