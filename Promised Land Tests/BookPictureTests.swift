import Testing
import UIKit
@testable import Promised_Land

@MainActor
@Test func everyBookPictureLoadsAtHeaderSize() {
    for book in BibleCatalog.books {
        let name = "book_\(book.id)"
        let image = UIImage(named: name)
        #expect(image?.size == CGSize(width: 390, height: 300), "\(name) must load at 390 × 300 points")
    }
}
