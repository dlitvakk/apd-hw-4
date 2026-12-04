import SwiftUI

struct DiscoveryView: View {
    let model: DiscoveryViewModel
    let favorites: FavoritesStore

    var body: some View {
        VStack(spacing: 24) {
            breedPicker
            Spacer()
            content
            Spacer()
        }
        .padding()
    }

    private var breedPicker: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                ForEach(BreedFilter.allCases, id: \.self) { option in
                    Button(option.rawValue.capitalized) { model.select(option) }
                        .buttonStyle(.bordered)
                        .tint(model.filter == option ? .accentColor : .gray)
                        .disabled(model.isLoading)
                        .accessibilityIdentifier("breed.\(option.rawValue)")
                        .accessibilityAddTraits(model.filter == option ? .isSelected : [])
                }
            }
            Text("Filter: \(model.filter.rawValue)")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("breed.selection")
                .accessibilityValue(model.filter.rawValue)
        }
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
                    .foregroundStyle(Theme.pink)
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
