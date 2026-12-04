import Foundation

enum BreedFilter: String, CaseIterable, Codable {
    case all, tabby, siamese

    /// Value passed to `CatService.nextCat(breedID:)`.
    var breedID: String? { self == .all ? nil : rawValue }
}
