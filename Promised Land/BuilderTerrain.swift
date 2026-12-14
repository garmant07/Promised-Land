import Foundation

/// The ground terrain assigned to a book's Place.
enum BuilderTerrain: String {
    case grass
    case desert

    /// Books not listed here intentionally use grass.
    static let byBookID: [String: BuilderTerrain] = [
        "exodus": .desert,
        "leviticus": .desert,
        "numbers": .desert,
        "deuteronomy": .desert
    ]

    static func forBookID(_ bookID: String) -> BuilderTerrain {
        byBookID[bookID] ?? .grass
    }
}
