import SwiftUI

struct RootView: View {
    enum Screen { case discovery, favorites }

    let model: DiscoveryViewModel
    let favorites: FavoritesStore
    @State private var screen: Screen = .discovery

    var body: some View {
        VStack(spacing: 0) {
            // State lives in the view model and stores (owned above), so swapping the
            // visible screen never cancels or restarts a request.
            switch screen {
            case .discovery: DiscoveryView(model: model, favorites: favorites)
            case .favorites: FavoritesView(favorites: favorites)
            }
            Divider()
            HStack {
                navButton("Discover", .discovery, id: "nav.discovery")
                navButton("Favorites", .favorites, id: "nav.favorites")
            }
            .padding(.vertical, 8)
        }
        .background(Theme.background)
        .tint(Theme.pink)
    }

    private func navButton(_ title: String, _ target: Screen, id: String) -> some View {
        Button(title) { screen = target }
            .frame(maxWidth: .infinity)
            .fontWeight(screen == target ? .bold : .regular)
            .accessibilityIdentifier(id)
            .accessibilityAddTraits(screen == target ? .isSelected : [])
    }
}
