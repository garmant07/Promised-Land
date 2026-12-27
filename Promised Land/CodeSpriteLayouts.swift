import Foundation

extension SceneLayout {
    func islandEvents(bookID: String, at stage: Int) -> [SceneEvent] {
        CodeSpriteLayouts.layout(for: bookID, source: self).events(at: stage)
    }
}

enum CodeSpriteLayouts {
    static func layout(for bookID: String, source: SceneLayout) -> SceneLayout {
        source
    }

    static func chapterSprite(for bookID: String, event: SceneEvent) -> String {
        event.sprite
    }
}
