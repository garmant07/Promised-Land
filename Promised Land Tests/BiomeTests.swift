import Testing
@testable import Promised_Land

@MainActor
struct BiomeTests {
    @Test("Every book has its approved fixed biome")
    func everyBookHasApprovedBiome() {
        let grassBooks: Set<String> = [
            "genesis", "ezra", "deuteronomy", "joshua", "judges", "ruth", "1samuel", "2samuel", "1kings", "2kings",
            "esther", "job", "psalms", "proverbs", "ecclesiastes", "songofsongs", "jeremiah", "ezekiel", "daniel",
            "hosea", "joel", "amos", "micah", "nahum", "habakkuk", "haggai", "zechariah", "malachi", "matthew",
            "luke", "john", "galatians", "philippians", "colossians", "romans", "1thessalonians", "titus", "philemon",
            "james", "2john", "1john", "3john", "revelation"
        ]
        let sandBooks: Set<String> = [
            "exodus", "leviticus", "numbers", "1chronicles", "2chronicles", "nehemiah", "lamentations",
            "zephaniah", "isaiah", "obadiah", "mark", "acts", "1corinthians", "2corinthians", "ephesians",
            "2thessalonians", "1timothy", "2timothy", "hebrews", "1peter", "2peter", "jonah", "jude"
        ]

        let books = PlaceData.all
        #expect(books.count == 66)
        #expect(PlaceData.spec(for: "genesis").biome == .grass)
        #expect(PlaceData.spec(for: "exodus").biome == .sand)
        #expect(BibleCatalog.book(id: "library") == nil)
        #expect(grassBooks.union(sandBooks).count == 66)
        #expect(Set(books.map(\.bookID)) == grassBooks.union(sandBooks))

        for bookID in grassBooks {
            #expect(PlaceData.spec(for: bookID).biome == .grass)
        }
        for bookID in sandBooks {
            #expect(PlaceData.spec(for: bookID).biome == .sand)
        }
    }
}
