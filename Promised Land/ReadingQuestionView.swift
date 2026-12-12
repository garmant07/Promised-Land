import SwiftUI
import SwiftData

/// The actions available from the after-chapter sheet, kept pure for the answer/count rules.
enum ReadingQuestionFlow {
    enum Action {
        case answer
        case skip
        case backToReading
    }

    static func showsSkip(strictMode: Bool) -> Bool {
        !strictMode
    }

    static func countsChapter(_ action: Action, strictMode: Bool) -> Bool {
        switch action {
        case .answer:
            true
        case .skip:
            !strictMode
        case .backToReading:
            false
        }
    }
}

/// The question set lives in the reader's session, including while its verse is revisited.
struct ReadingQuestionView: View {
    let book: Book
    let chapter: Int
    let strictMode: Bool
    @Bindable var session: ChapterFinishSession
    let passage: ChapterText?
    var onCounted: (String) -> Void
    var onLookAgain: (ReaderRoute?) -> Void

    @Environment(\.bibleService) private var bible
    @Environment(\.isWideWindow) private var isWide
    @AppStorage(ReaderSettings.theme) private var themeRaw = ReaderTheme.cream.rawValue
    @State private var loadedEvidence: QuestionVerseEvidence?
    private var translation = TranslationChoice()
    @AppStorage(FirstJourneyStore.stepKey) private var firstJourneyStepRaw = FirstJourneyStep.notStarted.rawValue
    @State private var quizGuideVisible = false

    private var isFirstJourneyPsalm1: Bool {
        firstJourneyStepRaw == FirstJourneyStep.reading.rawValue && book.id == "psalms" && chapter == 1
    }

    private var theme: ReaderTheme { ReaderTheme(rawValue: themeRaw) ?? .cream }

    var body: some View {
        GeometryReader { geometry in
            if isWide {
                WideQuestionScene(theme: theme, landscape: session.question != nil && geometry.size.width > geometry.size.height,
                                  questionNumber: session.index, questionCount: session.questions?.count ?? 0,
                                  showsSkip: ReadingQuestionFlow.showsSkip(strictMode: strictMode),
                                  onClose: { onLookAgain(nil) }, onSkip: skip,
                                  cardWidth: session.question == nil ? 680 : 620,
                                  scrollPosition: $session.questionScrollPosition,
                                  isReflection: session.questions?.isEmpty == true) {
                    if let question = session.question {
                        questionCard(question)
                    } else if session.questions != nil {
                        WrittenReflectionCard(book: book, chapter: chapter, theme: theme, session: session) { saved in
                            onCounted(saved ? "Reflection saved" : "Reflection counted")
                        }
                    } else {
                        ProgressView().frame(maxWidth: .infinity, minHeight: 200)
                    }
                }
            } else {
            ScrollView {
                VStack(spacing: 0) {
                    FinishQuestionHeader(theme: theme, questionNumber: session.index,
                                         questionCount: session.questions?.count ?? 0,
                                         showsSkip: ReadingQuestionFlow.showsSkip(strictMode: strictMode),
                                         onClose: { onLookAgain(nil) }, onSkip: skip)
                    if !session.isMissed {
                        FinishIslandPicture(theme: theme).padding(.top, 6).padding(.bottom, 16)
                    } else {
                        Color.clear.frame(height: 52)
                    }
                    Group {
                        if let question = session.question {
                            questionCard(question)
                        } else if session.questions != nil {
                            WrittenReflectionCard(book: book, chapter: chapter, theme: theme, session: session) { saved in
                                onCounted(saved ? "Reflection saved" : "Reflection counted")
                            }
                        } else {
                            ProgressView().frame(maxWidth: .infinity, minHeight: 200)
                        }
                    }
                    .frame(minHeight: max(0, geometry.size.height - (session.isMissed ? 100 : 216)))
                    .background(theme.card, in: UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32))
                }
                .frame(minHeight: geometry.size.height, alignment: .top)
            }
            .scrollIndicators(.hidden)
            .scrollPosition($session.questionScrollPosition)
            .background(theme.finishPage.ignoresSafeArea())
            }
        }
        .safeAreaInset(edge: .top, spacing: 8) {
            if isFirstJourneyPsalm1 && quizGuideVisible {
                FirstJourneyBubble(
                    text: "Answer a few quick questions about what you read. You'll see why each answer is right.",
                    buttonTitle: "Got it",
                    onButton: { quizGuideVisible = false }
                )
                .padding(.horizontal, 16)
            }
        }
        .onAppear { if isFirstJourneyPsalm1 { quizGuideVisible = true } }
        .presentationDragIndicator(.hidden)
        .presentationDetents([.large])
        .presentationBackground(theme.finishPage)
        .task(id: "\(session.index)-\(session.isMissed)-\(translation.current?.rawValue ?? "")") {
            loadedEvidence = nil
            guard session.isMissed, let question = session.question else { return }
            let evidence = await QuestionVerseEvidence.load(question: question, passage: passage, service: bible, translation: translation.current)
            guard !Task.isCancelled else { return }
            loadedEvidence = evidence
        }
        .task {
            session.prepare {
                #if DEBUG
                // Lets the real no-questions flow be checked while all bundled chapters have questions.
                if ProcessInfo.processInfo.arguments.contains("-readerReflection") { return [] }
                #endif
                return QuestionData.quizQuestions(bookID: book.id, chapter: chapter, service: bible, translation: translation.current)
            }
        }
    }

    @ViewBuilder
    private func questionCard(_ question: ChapterQuestion) -> some View {
        let evidence = loadedEvidence ?? QuestionVerseEvidence.resolve(question: question, passage: passage, service: bible, translation: translation.current)
        switch question.format {
        case .multipleChoice:
            MultipleChoiceQuestionView(bookName: book.name, chapter: chapter, question: question,
                questionNumber: session.index + 1, questionCount: session.questions?.count ?? 0,
                theme: theme, answer: $session.answer, verseText: evidence.text, evidenceHeading: evidence.heading,
                onLookAgain: { onLookAgain(evidence.citation.firstRoute) }, onContinue: continueQuestion)
        case .trueFalse:
            TrueFalseQuestionView(bookName: book.name, chapter: chapter, question: question,
                questionNumber: session.index + 1, questionCount: session.questions?.count ?? 0,
                theme: theme, answer: $session.answer, verseText: evidence.text, evidenceHeading: evidence.heading,
                onLookAgain: { onLookAgain(evidence.citation.firstRoute) }, onContinue: continueQuestion)
        case .fillInBlank:
            FillInBlankQuestionView(bookName: book.name, chapter: chapter, question: question,
                questionNumber: session.index + 1, questionCount: session.questions?.count ?? 0,
                theme: theme, answer: $session.answer, verseText: evidence.text, evidenceHeading: evidence.heading,
                onLookAgain: { onLookAgain(evidence.citation.firstRoute) }, onContinue: continueQuestion)
        }
    }

    private func continueQuestion() {
        if session.advance() { onCounted("\(session.questions?.count ?? 0) questions answered") }
    }

    private func skip() {
        guard ReadingQuestionFlow.countsChapter(.skip, strictMode: strictMode), session.claimCount() else { return }
        onCounted("Chapter counted")
    }
}

/// "Keep reading · 2:41" while the reading time runs (counting down, with a ring that fills);
/// once it's done, "Mark complete", or "Mark complete again" for a chapter already read.
struct FinishButton: View {
    let progress: Double
    let enabled: Bool
    /// Seconds of reading time still to go.
    var remaining: Double = 0
    /// The chapter has been read before.
    var readBefore = false
    var readerTheme: ReaderTheme? = nil
    let action: () -> Void

    static func title(readBefore: Bool) -> String { readBefore ? "Mark complete again" : "Mark complete" }

    /// What the button says: the time left while reading, then Mark complete (again).
    static func label(enabled: Bool, remaining: Double, readBefore: Bool) -> String {
        if enabled { return title(readBefore: readBefore) }
        let left = Int(remaining.rounded(.up))
        return left > 0 ? "Keep reading \u{00B7} \(left / 60):\(String(format: "%02d", left % 60))" : "Keep reading"
    }

    /// The time left in words, for VoiceOver ("2 minutes 41 seconds left").
    static func spokenTimeLeft(_ remaining: Double) -> String {
        let left = Int(remaining.rounded(.up))
        let m = left / 60, s = left % 60
        let parts = (m > 0 ? ["\(m) minute\(m == 1 ? "" : "s")"] : []) + (s > 0 || m == 0 ? ["\(s) second\(s == 1 ? "" : "s")"] : [])
        return parts.joined(separator: " ") + " left"
    }

    var body: some View {
        Button(action: action) {
            if ReadingGate.readingTimerEnabled {
                HStack(spacing: 10) {
                    ZStack {
                        Circle().stroke((readerTheme?.onText ?? Color.onPrimary).opacity(0.3), lineWidth: 3)
                        Circle().trim(from: 0, to: progress)
                            .stroke(readerTheme?.onText ?? Color.onPrimary, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        if enabled { Image(systemName: "checkmark").font(.caption.weight(.bold)) }
                    }
                    .frame(width: 22, height: 22)
                    Text(Self.label(enabled: enabled, remaining: remaining, readBefore: readBefore))
                        .monospacedDigit()
                        .contentTransition(.numericText(countsDown: true))
                        // The digits roll once a second, and the switch to Mark complete eases in.
                        .animation(.easeInOut(duration: 0.25), value: Self.label(enabled: enabled, remaining: remaining, readBefore: readBefore))
                }
            } else {
                Text(Self.title(readBefore: readBefore))
            }
        }
        .buttonStyle(readerTheme.map { AnyButtonStyle(ReaderPillButtonStyle(theme: $0)) }
                     ?? AnyButtonStyle(PrimaryButtonStyle()))
        .opacity(enabled ? 1 : 0.75)
        .disabled(!enabled)
        .accessibilityLabel(Self.title(readBefore: readBefore))
        .accessibilityValue(enabled ? "Ready" : "Read to the end")
    }
}

#Preview("Question") {
    ReadingQuestionView(book: BibleCatalog.books[0], chapter: 1, strictMode: false,
                        session: ChapterFinishSession(), passage: nil, onCounted: { _ in }, onLookAgain: { _ in })
        .modelContainer(PreviewData.container)
}
