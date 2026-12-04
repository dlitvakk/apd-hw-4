import SwiftUI

struct DiscoveryView: View {
    let model: DiscoveryViewModel
    let favorites: FavoritesStore

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            content
            Spacer()
        }
        .padding()
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading:
            ProgressView("Finding a cat…")
                .accessibilityIdentifier("cat.loading")

        case .loaded(let cat):
            VStack(spacing: 16) {
                Image(systemName: cat.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 160, height: 160)
                    .accessibilityIdentifier("cat.image")
                Text(cat.id)
                    .font(.title)
                    .accessibilityIdentifier("cat.name")
                    .accessibilityValue(cat.id)
                Text(cat.breedName).foregroundStyle(.secondary)
                HStack(spacing: 16) {
                    Button("Next") { model.next() }
                        .accessibilityIdentifier("cat.next")
                    Button("Favorite") { favorites.add(cat) }
                        .accessibilityIdentifier("cat.favorite")
                }
                .buttonStyle(.borderedProminent)
            }

        case .error:
            VStack(spacing: 16) {
                Text("Could not load a cat.")
                    .accessibilityIdentifier("cat.error")
                Button("Retry") { model.retry() }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("cat.retry")
            }
        }
    }
}
