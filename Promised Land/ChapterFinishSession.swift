import SwiftUI

/// Owned by the reader, so dismissing the question sheet to revisit a verse never
/// picks a new set or loses the current answer.
@Observable
final class ChapterFinishSession {
    private(set) var questions: [ChapterQuestion]?
    private(set) var index = 0
    var answer = MultipleChoiceAnswerState()
    var reflection = ""
    // Transient UI state belongs to the reading session, not to a sheet that may adapt on resize.
    var reflectionNotebook: JournalNotebook?
    var questionScrollPosition = ScrollPosition()
    private(set) var didCount = false

    var question: ChapterQuestion? {
        guard let questions, questions.indices.contains(index) else { return nil }
        return questions[index]
    }
    var isMissed: Bool { answer.revealed && !answer.isRight }
    var canSaveReflection: Bool { Self.canSaveReflection(reflection) && !didCount }

    static func canSaveReflection(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
    }

    func prepare(_ makeQuestions: () -> [ChapterQuestion]) {
        guard questions == nil else { return }
        questions = makeQuestions()
    }

    /// Wrong answers may continue after the verse is shown, just like correct answers.
    /// Returns true exactly once, when the final question has been completed.
    func advance() -> Bool {
        guard !didCount, let questions, answer.revealed else { return false }
        if index + 1 < questions.count {
            index += 1
            answer = MultipleChoiceAnswerState()
            return false
        }
        return claimCount()
    }

    /// Count even when saving the private note fails, but never count invalid or repeated submissions.
    func saveReflection(_ save: () throws -> Void) -> Bool? {
        guard canSaveReflection else { return nil }
        let saved: Bool
        do { try save(); saved = true } catch { saved = false }
        guard claimCount() else { return nil }
        return saved
    }

    func claimCount() -> Bool {
        guard !didCount else { return false }
        didCount = true
        return true
    }
}

struct ChapterReadResult: Identifiable {
    let id = UUID()
    let growth: ChapterGrowthStep
    let chapter: Int
    let firstRead: Bool
    let detail: String
    let streak: Int
    var previousCount: Int = 0
    var currentCount: Int = 1
    var crownChapters: Int = 0
    var completedBook: Bool = false

    static func earnsVolume(checkedChapters: Set<Int>, chapter: Int) -> Bool {
        !checkedChapters.contains(chapter)
    }

    static func nextChapter(chapter: Int, total: Int) -> Int? {
        chapter < total ? chapter + 1 : nil
    }
}

extension ChapterReadResult {
    enum Screen: Equatable { case chapterRead, rereadEnd, rereadToday, bookDone }
    static func screen(firstRead: Bool, previous: Int, current: Int, completedBook: Bool) -> Screen {
        if completedBook { return .bookDone }
        if firstRead { return .chapterRead }
        return current > previous ? .rereadEnd : .rereadToday
    }
    var screen: Screen { Self.screen(firstRead: firstRead, previous: previousCount, current: currentCount, completedBook: completedBook) }
}
