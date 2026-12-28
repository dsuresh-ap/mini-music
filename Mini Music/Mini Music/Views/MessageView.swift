import SwiftUI

/// Mini, a short message, and one thing to do about it.
struct MessageView: View {
    let image: ImageResource
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let actionTitle: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(image)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.inkSoft)
            }
            .multilineTextAlignment(.center)
            .padding(32)
            .frame(maxWidth: 480)
            .containerRelativeFrame([.horizontal, .vertical])
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            Button(actionTitle, action: action)
                .buttonStyle(.wide)
                .frame(maxWidth: 480)
                .padding(24)
        }
    }
}

#Preview {
    MessageView(
        image: .miniAwake,
        title: "Hello, I’m Mini",
        message: "Ask a grown-up to let me play the songs in your Apple Music library.",
        actionTitle: "Connect Apple Music"
    ) {}
    .background(.ground)
}
