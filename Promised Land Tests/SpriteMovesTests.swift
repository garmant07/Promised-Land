import Testing
@testable import Promised_Land

@MainActor
struct SpriteMovesTests {
    @Test("Move table covers its moves and every scene and starter sprite")
    func coverage() throws {
        let table = try #require(SpriteMoves.shared)
        #expect(table.ms.count == 23)
        #expect(SpriteMove.allCases.count == 23)
        for move in SpriteMove.allCases { #expect(table.durationMilliseconds(for: move) != nil) }
        #expect(table.moves.count == 909)
        for book in BibleCatalog.books {
            guard let scene = SceneSystem.layout(for: book.id) else { continue }
            for event in scene.events {
                #expect(table.move(for: event.sprite) != nil, "\(event.sprite)")
            }
        }
        for sprite in StarterTileArt.sprites {
            #expect(table.move(for: sprite.name) != nil, "\(sprite.name)")
        }
    }
}
