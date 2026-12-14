import Testing
import Foundation
@testable import Promised_Land

@MainActor
struct ChapterFinishTests {
    func question(format: QuestionFormat = .multipleChoice) -> ChapterQuestion {
        ChapterQuestion(bookID: "genesis", chapter: 1, prompt: "What did God create? (1:3)",
                        options: ["Light", "Dry land", "Birds"], answer: 0,
                        reference: "Genesis 1:3", reviewed: true, format: format)
    }

    @Test("Skip rules and Kids Strict default are preserved")
    func skipRules() {
        #expect(!ReadingQuestionFlow.showsSkip(strictMode: true))
        #expect(ReadingQuestionFlow.showsSkip(strictMode: false))
        #expect(!ReadingQuestionFlow.countsChapter(.skip, strictMode: true))
        #expect(!ReadingQuestionFlow.countsChapter(.backToReading, strictMode: false))
        #expect(ReadingStrictness.defaultFor(ageGroup: AgeGroup.under13.rawValue) == .strict)
        #expect(ChapterReadResult.nextChapter(chapter: 50, total: 50) == nil)
        #expect(ChapterReadResult.nextChapter(chapter: 49, total: 50) == 50)
    }

    @Test("Choose then Check works for every format; wrong answers advance and three count once",
           arguments: [QuestionFormat.multipleChoice, .trueFalse, .fillInBlank])
    func questionsCountOnce(format: QuestionFormat) {
        let flow = ChapterFinishSession()
        flow.prepare { Array(repeating: question(format: format), count: 3) }
        var counts = 0
        for index in 0..<3 {
            #expect(flow.index == index)
            flow.answer.choose(1)
            #expect(!flow.answer.revealed)
            #expect(!flow.advance())
            flow.answer.check(correctIndex: 0)
            #expect(flow.isMissed)
            if flow.advance() { counts += 1 }
        }
        #expect(counts == 1)
        #expect(flow.didCount)
        #expect(!flow.advance())
        #expect(!flow.claimCount())
    }

    @Test("Read it again preserves the exact question set, index and checked answer")
    func resumeSameQuestion() {
        let flow = ChapterFinishSession()
        flow.prepare { [question(), question(format: .trueFalse), question(format: .fillInBlank)] }
        flow.answer.choose(0)
        flow.answer.check(correctIndex: 0)
        #expect(!flow.advance())
        flow.answer.choose(1)
        flow.answer.check(correctIndex: 0)
        let original = flow.questions
        let answer = flow.answer
        // The sheet's prepare runs again after dismissal; it must not regenerate its set.
        flow.prepare { [] }
        #expect(flow.questions == original)
        #expect(flow.index == 1)
        #expect(flow.answer == answer)
        #expect(flow.isMissed)
    }

    @Test("Short reflections cannot save; a failed save still counts once")
    func reflectionFailure() {
        enum SaveError: Error { case failed }
        let flow = ChapterFinishSession()
        for text in ["", " ", "a", " a \n"] {
            flow.reflection = text
            #expect(!flow.canSaveReflection)
            #expect(flow.saveReflection { Issue.record("Invalid text reached saving") } == nil)
            #expect(!flow.didCount)
        }
        flow.reflection = "A thought"
        #expect(flow.canSaveReflection)
        #expect(flow.saveReflection { throw SaveError.failed } == false)
        #expect(flow.didCount)
        #expect(flow.saveReflection { Issue.record("Saved twice") } == nil)
        let success = ChapterFinishSession()
        success.reflection = "OK"
        #expect(success.saveReflection {} == true)
        #expect(success.didCount)
    }

    @Test("Only a first checked read earns the completion volume chip")
    func firstReadVolume() {
        #expect(ChapterReadResult.earnsVolume(checkedChapters: [], chapter: 1))
        #expect(ChapterReadResult.earnsVolume(checkedChapters: [2, 3], chapter: 1))
        #expect(!ChapterReadResult.earnsVolume(checkedChapters: [1, 2], chapter: 1))
    }

    @Test("Wrong-answer evidence uses the selected passage and reference, without network")
    func selectedTranslationEvidence() {
        let mock = MockBibleService()
        let passage = ChapterText(bookID: "genesis", chapter: 1, translation: "BSB",
                                  verses: [Verse(number: 3, text: "And God said, “Let there be light,” and there was light.")],
                                  copyright: "Test", fetched: .now)
        let evidence = QuestionVerseEvidence.resolve(question: question(), passage: passage, service: mock, translation: .bsb)
        #expect(evidence.citation.firstRoute.verse == 3)
        #expect(evidence.text == "3 And God said, “Let there be light,” and there was light. (BSB)")
        #expect(mock.requests == 0)
    }

    @Test("The growth card uses Place growth instead of Genesis's scene caption")
    func growthCardUsesPlaceCaption() {
        let book = BibleCatalog.books[0]
        let end = ChapterGrowthStep.next(book: book, checkedChapters: [], chapter: 1)
        let result = ChapterReadResult(growth: end, chapter: 1, firstRead: true, detail: "3 questions answered", streak: 1)
        let island = Island.build(chapters: [("genesis", 1, Date())], quizzes: [], verses: [])
        let reveal = RevealPlanner.plan(island: island, before: [:], chapterOrder: ["genesis": [1]]).steps
        let spec = PlaceData.spec(for: book.id)
        let expected = spec.pieces[end.changedPieceIndices[0]].caption
        #expect(end.cardCaption == expected)
        #expect(result.growth.cardCaption == end.cardCaption)
        #expect(reveal.first?.caption == "Genesis 1: The tree of life sprouts")
        #expect(end.sprite == "obj_genesis_life_1")
    }

    @Test("A book without scene captions keeps the current Place caption on cards and reveal")
    func placeFallback() throws {
        let book = try #require(BibleCatalog.book(id: "psalms"))
        let expected = PlaceData.spec(for: book.id).pieces[0].caption
        let growth = ChapterGrowthStep.next(book: book, checkedChapters: [], chapter: 1)
        #expect(growth.cardCaption == expected)
        let island = Island.build(chapters: [(book.id, 1, Date())], quizzes: [], verses: [])
        let reveal = RevealPlanner.plan(island: island, before: [:], chapterOrder: [book.id: [1]])
        #expect(reveal.steps.first?.caption == "Psalms 1: \(expected)")
        #expect(growth.sprite == nil)
    }

    @Test("Growth cards use the changed Place caption for scene and Place books", arguments: ["genesis", "exodus", "ruth", "psalms"])
    func captionsMatch(bookID: String) throws {
        let book = try #require(BibleCatalog.book(id: bookID))
        let end = ChapterGrowthStep.next(book: book, checkedChapters: [1], chapter: 2)
        let spec = PlaceData.spec(for: bookID)
        let after = PlaceGrowth.after(end.step, spec: spec, chapters: book.chapterCount)
        let before = PlaceGrowth.after(end.step - 1, spec: spec, chapters: book.chapterCount)
        let expected: String
        if after.lastPieces.isEmpty {
            expected = "flowers bloom across \(spec.name)"
        } else if after.lastPieces.allSatisfy({ before.pieces[$0] == nil }) {
            expected = after.lastPieces.map { spec.pieces[$0].caption }.joined(separator: ", and ")
        } else {
            expected = after.lastPieces.map { spec.pieces[$0].growCaption ?? spec.pieces[$0].caption }.joined(separator: ", and ")
        }
        #expect(end.cardCaption == expected)
    }

    @Test("A chapter that changes one piece records that piece at its new level")
    func oneChangedPiece() throws {
        var found: (Book, Int)?
        search: for book in BibleCatalog.books {
            let spec = PlaceData.spec(for: book.id)
            for step in 1...book.chapterCount {
                let after = PlaceGrowth.after(step, spec: spec, chapters: book.chapterCount)
                if after.lastPieces.count == 1 {
                    found = (book, step)
                    break search
                }
            }
        }
        let (book, step) = try #require(found)
        let growth = ChapterGrowthStep(book: book, step: step)
        let spec = PlaceData.spec(for: book.id)
        let after = PlaceGrowth.after(step, spec: spec, chapters: book.chapterCount)
        #expect(growth.changedPieceIndices == after.lastPieces)
        #expect(after.pieces[growth.changedPieceIndices[0]] != nil)
    }

    @Test("A chapter that changes two pieces records both pieces")
    func twoChangedPieces() throws {
        var found: (Book, Int)?
        search: for book in BibleCatalog.books {
            let spec = PlaceData.spec(for: book.id)
            for step in 1...book.chapterCount {
                let after = PlaceGrowth.after(step, spec: spec, chapters: book.chapterCount)
                if after.lastPieces.count == 2 {
                    found = (book, step)
                    break search
                }
            }
        }
        let (book, step) = try #require(found)
        let growth = ChapterGrowthStep(book: book, step: step)
        #expect(growth.changedPieceIndices.count == 2)
        #expect(growth.flourishCount == 0)
    }

    @Test("A flourish-only chapter records flowers instead of a piece")
    func flourishOnlyChapter() throws {
        var found: (Book, Int)?
        search: for book in BibleCatalog.books {
            let spec = PlaceData.spec(for: book.id)
            for step in 1...book.chapterCount {
                let after = PlaceGrowth.after(step, spec: spec, chapters: book.chapterCount)
                if after.lastPieces.isEmpty, after.flourish > 0 {
                    found = (book, step)
                    break search
                }
            }
        }
        let (book, step) = try #require(found)
        let growth = ChapterGrowthStep(book: book, step: step)
        let placeName = PlaceData.spec(for: book.id).name
        #expect(growth.changedPieceIndices.isEmpty)
        #expect(growth.flourishCount > 0)
        #expect(growth.cardCaption == "flowers bloom across \(placeName)")
    }

    @Test("A zero-growth state records no changed piece and no flourish")
    func noChange() {
        let book = BibleCatalog.books[0]
        let spec = PlaceData.spec(for: book.id)
        let growth = PlaceGrowth.after(0, spec: spec, chapters: book.chapterCount)
        #expect(growth.lastPieces.isEmpty)
        #expect(growth.flourish == 0)
    }

    @Test("Next growth is based on distinct checked chapters, even when reading out of order")
    func nextGrowth() {
        let book = BibleCatalog.books[0]
        #expect(ChapterGrowthStep.next(book: book, checkedChapters: [12, 20], chapter: 5).step == 3)
        #expect(ChapterGrowthStep.next(book: book, checkedChapters: [12, 20], chapter: 20).step == 2)
    }

    @Test("Caption lookup leaves reveal identity, steps, timing, focus and changes unchanged")
    func revealUnchanged() {
        let dates = (1...3).map { ("genesis", $0, Date()) }
        let island = Island.build(chapters: dates, quizzes: [], verses: [])
        let plan = RevealPlanner.plan(island: island, before: [:], chapterOrder: ["genesis": [1, 2, 3]])
        #expect(plan.steps.map(\.id) == ["genesis-1", "genesis-2", "genesis-3"])
        #expect(plan.steps.map(\.kind) == [.found, .grow, .grow])
        #expect(plan.steps.map(\.duration) == [3.4, 2.8, 2.8])
        for (offset, step) in plan.steps.enumerated() {
            #expect(step.changes == RevealPlanner.changes(island: island, bookID: "genesis", from: offset, to: offset + 1))
            #expect(step.focus == step.changes.first?.index)
            #expect(step.progress == Double(offset + 1) / 50)
        }
        #expect(plan.initial[plan.steps[0].focus] == 0)
        #expect(SceneSystem.revealKind(from: 0, to: 1) == .pop)
        #expect(SceneSystem.revealKind(from: 1, to: 2) == .crossfade)
    }

    @Test("Read it again targets the cited line inside a long prose paragraph")
    func citedLineLocation() async throws {
        let text = try await LocalBibleService().chapter(bookID: "genesis", chapter: 1, translation: .asv)
        let blocks = PassageLayout.blocks(for: text, layout: .paragraphs, showHeadings: true)
        let index = try #require(PassageLayout.blockIndex(containing: 28, in: blocks))
        let block = blocks[index]
        let style = PassageStyle(theme: .clay, size: 19, fontChoice: .serif, showNumbers: true, showItalics: true)
        let offset = ReaderVerseLocation.offset(block: block, style: style, dropCap: false, verse: 28, width: 346)
        #expect(offset > 300)
        #expect(offset.isFinite)
        #expect(ReaderVerseLocation.offset(block: block, style: style, dropCap: false, verse: 28, width: .nan) == 0)
        #expect(ReaderVerseLocation.offset(block: block, style: style, dropCap: false, verse: block.firstVerse ?? 24, width: 346) == 0)
    }

    @Test("New finish screen text and controls pass AA in every theme", arguments: ReaderTheme.allCases)
    func contrast(theme: ReaderTheme) {
        let pairs = [
            (theme.endInkHex, theme.endCardHex), (theme.finishInkHex, theme.finishPageHex),
            (theme.finishInkHex, theme.finishChipHex), ("3B2417", theme.finishInkHex),
            (theme.textHex, theme.cardHex), (theme.displaySecondaryHex, theme.cardHex),
            (theme.textHex, theme.pageHex), (theme.onTextHex, theme.textHex),
            (theme.rightInkHex, theme.rightFillHex), (theme.wrongInkHex, theme.wrongFillHex),
            ("3B2417", "F2C55C")
        ]
        for (ink, fill) in pairs {
            #expect(ReaderContrast.ratio(ink, fill) >= 4.5, "\(theme.title) \(ink) on \(fill)")
        }
    }
}
