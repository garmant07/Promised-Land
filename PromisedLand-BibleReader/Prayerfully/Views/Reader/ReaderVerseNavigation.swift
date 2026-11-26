import SwiftUI

extension ReaderView {
    func handleReaderNavigationRequest(_ request: ReaderNavigationRequest?) {
        guard let request else { return }

        let page = BibleChapterPosition.index(bookID: request.bookID, chapter: request.chapter)
        selectedPage = page
        settledPage = page
        selectedVerseNumbers.removeAll()
        navigationTarget = request
        refreshChapterWindow()
        refreshRenderingCache()
        readerNavigationRouter.clearPendingRequest(id: request.id)
        startNavigationGlow()
    }

    private func startNavigationGlow() {
        navigationGlowTask?.cancel()
        navigationGlowOpacity = reduceMotion ? 0.18 : 0

        navigationGlowTask = Task { @MainActor in
            if reduceMotion {
                try? await Task.sleep(for: .seconds(1.5))
            } else {
                withAnimation(.easeInOut(duration: 0.75)) {
                    navigationGlowOpacity = 0.22
                }
                try? await Task.sleep(for: .milliseconds(750))
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.75)) {
                    navigationGlowOpacity = 0
                }
                try? await Task.sleep(for: .milliseconds(750))
            }

            guard !Task.isCancelled else { return }
            navigationTarget = nil
            navigationGlowOpacity = 0
        }
    }
}
