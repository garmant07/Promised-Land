import SwiftUI
import SwiftData

/// A sheet keeps its presentation and local editing state while its parent window resizes.
struct ReaderCardSizing: PresentationSizing {
    let size: CGSize?

    func proposedSize(for root: PresentationSizingRoot, context: PresentationSizingContext) -> ProposedViewSize {
        if let size { return ProposedViewSize(width: size.width, height: size.height) }
        return AutomaticPresentationSizing.automatic.proposedSize(for: root, context: context)
    }
}

private struct ReaderCardModifier: ViewModifier {
    let width: CGFloat
    let height: CGFloat
    let narrowRadius: CGFloat?
    @Environment(\.windowSize) private var windowSize

    func body(content: Content) -> some View {
        let wide = WindowLayout.isWide(width: windowSize.width)
        content
                .presentationSizing(ReaderCardSizing(size: wide ? CGSize(
                    width: min(width, max(0, windowSize.width - 48)),
                    height: min(height, max(0, windowSize.height - 64))) : nil))
                .presentationCornerRadius(wide ? 30 : narrowRadius)
                .presentationDragIndicator(wide ? .hidden : .automatic)
    }
}

extension View {
    func readerCard(width: CGFloat, height: CGFloat, narrowRadius: CGFloat? = nil) -> some View {
        modifier(ReaderCardModifier(width: width, height: height, narrowRadius: narrowRadius))
    }

    func readerSearchPresentation<Destination: View>(item: Binding<ReaderSearchTarget?>,
                                                     @ViewBuilder content: @escaping (ReaderSearchTarget) -> Destination) -> some View {
        modifier(ReaderSearchPresentation(item: item, destination: content))
    }

    func readerFinishPresentation<Destination: View>(isPresented: Binding<Bool>, onDismiss: @escaping () -> Void,
                                                     @ViewBuilder content: @escaping () -> Destination) -> some View {
        modifier(ReaderFinishPresentation(isPresented: isPresented, onDismiss: onDismiss, destination: content))
    }

    func readerCelebration(theme: ReaderTheme, width: CGFloat = 520) -> some View {
        modifier(ReaderCelebration(theme: theme, width: width))
    }
}

private struct ReaderFinishPresentation<Destination: View>: ViewModifier {
    @Binding var isPresented: Bool
    let onDismiss: () -> Void
    @ViewBuilder let destination: () -> Destination
    @Environment(\.isWideWindow) private var isWide
    @State private var presentationWide: Bool?
    @State private var migrating = false

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: visible(wide: false), onDismiss: presentationEnded, content: destination)
            .fullScreenCover(isPresented: visible(wide: true), onDismiss: presentationEnded, content: destination)
            .onChange(of: isPresented, initial: true) { _, shown in
                if shown && presentationWide == nil { presentationWide = isWide }
            }
            .onChange(of: isWide) { _, wide in
                guard isPresented, presentationWide != wide else { return }
                // Finish dismissing the old container before opening its replacement. This is
                // a resize, not the person's Back/Skip action; the reader owns the finish session.
                migrating = true
                presentationWide = nil
            }
    }

    private func visible(wide: Bool) -> Binding<Bool> {
        Binding(get: { isPresented && presentationWide == wide }, set: { shown in
            if !shown && !migrating { isPresented = false }
        })
    }

    private func presentationEnded() {
        if migrating && isPresented {
            migrating = false
            presentationWide = isWide
        } else {
            migrating = false
            presentationWide = nil
            onDismiss()
        }
    }
}

private struct ReaderCelebration: ViewModifier {
    let theme: ReaderTheme
    let width: CGFloat
    @Environment(\.isWideWindow) private var isWide
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        if isWide {
            GeometryReader { geometry in
                ZStack {
                    ReaderIslandBackdrop().ignoresSafeArea()
                    Color(hex: ReaderTheme.tipsShadeHex).opacity(0.55).ignoresSafeArea()
                        .onTapGesture { dismiss() }
                    content
                        .frame(width: min(width, geometry.size.width - 48), height: min(740, geometry.size.height - 64))
                        .clipShape(RoundedRectangle(cornerRadius: 30))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } else {
            content
        }
    }
}

/// A still view of the saved island behind a celebration; it never owns or saves a camera.
struct ReaderIslandBackdrop: View {
    @CurrentAvatar private var avatar: Avatar
    @ProgressQuery private var progress: GameProgress
    @Query private var reads: [ChapterRead]
    @Query private var quizzes: [QuizPass]
    @Query private var verses: [VerseMemorised]
    @Query private var started: [BookStarted]
    @Query private var notes: [JournalEntry]
    @Query private var placements: [PlacedItem]
    @Query private var extras: [PlacedExtra]

    var body: some View {
        let firstPasses = Dictionary(grouping: quizzes.filter(\.passed), by: \.bookID)
            .compactMap { $0.value.min { $0.date < $1.date } }
        let placed = Dictionary(placements.map { ($0.key, IslandPlacement(x: $0.x, y: $0.y, rotation: $0.rotation, moved: $0.moved)) },
                                uniquingKeysWith: { first, _ in first })
        let placedExtras = extras.compactMap { e in
            ExtraKind(rawValue: e.kind).map { PlacedExtraInfo(id: e.uid, kind: $0, x: CGFloat(e.x), y: CGFloat(e.y), rotation: e.rotation) }
        }.sorted { $0.id < $1.id }
        let island = Island.build(chapters: reads.map { ($0.bookID, $0.chapterNumber, $0.date) },
                                  started: started.map { ($0.bookID, $0.date) },
                                  quizzes: firstPasses.map { ($0.bookID, $0.date) },
                                  verses: verses.map { ($0.bookID, $0.date) },
                                  features: progress.hasCompletedBible ? [.library, .throne] : [.library],
                                  placements: placed, unchecked: reads.filter { !$0.checked }.map { ($0.bookID, $0.chapterNumber) },
                                  extras: placedExtras, journalNotes: notes.count)
        PlatformScene(avatar: avatar, island: island, showsControls: false, paused: true)
            .background(Earthy.sea).allowsHitTesting(false).accessibilityHidden(true)
    }
}

private struct ReaderSearchPresentation<Destination: View>: ViewModifier {
    @Binding var item: ReaderSearchTarget?
    @ViewBuilder let destination: (ReaderSearchTarget) -> Destination

    func body(content: Content) -> some View {
        content
            .sheet(item: $item) { target in
                destination(target).readerCard(width: 620, height: 740)
                    .presentationCompactAdaptation(.fullScreenCover)
            }
    }
}

#Preview("Centred card") {
    Text("Go to").frame(maxWidth: .infinity, maxHeight: .infinity)
        .readerCard(width: 580, height: 700)
}
