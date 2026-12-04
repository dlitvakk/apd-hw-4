import SwiftUI

struct FavoritesView: View {
    let favorites: FavoritesStore

    var body: some View {
        if favorites.cats.isEmpty {
            Text("No favorites yet")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityIdentifier("favorites.empty")
        } else {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(favorites.cats) { cat in
                        row(for: cat)
                    }
                }
                .padding()
            }
        }
    }

    private func row(for cat: Cat) -> some View {
        HStack(spacing: 12) {
            Image(systemName: cat.imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 44, height: 44)
                .foregroundStyle(Theme.pink)
            VStack(alignment: .leading) {
                Text(cat.id).font(.headline)
                Text(cat.breedName).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Button("Remove") { favorites.remove(id: cat.id) }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("favorite.remove.\(cat.id)")
        }
        .padding()
        .background(Theme.softPink, in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("favorite.\(cat.id)")
        .accessibilityValue(cat.id)
    }
}
