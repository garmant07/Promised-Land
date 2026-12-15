import SwiftUI
import SwiftData
import UIKit

struct ReaderSearchTarget: Identifiable {
    let id = UUID()
    let query: String
    let translation: BibleTranslation
}

struct ReaderSearchView: View {
    let target: ReaderSearchTarget
    let theme: ReaderTheme
    let navigate: (ReaderRoute) -> Void
    var onBack: (() -> Void)? = nil
    @Environment(\.isWideWindow) private var isWide
    @Environment(\.dismiss) private var dismiss
    @Environment(\.bibleService) private var bible
    @Query(filter: #Predicate<ChapterRead> { $0.checked }) private var reads: [ChapterRead]
    @State private var model = BibleSearchModel()
    @State private var query: String
    @State private var scrolledByReader = false
    @State private var suggestedQuery: String?
    /// The result the arrow keys are on (nil until a key is pressed).
    @State private var highlightedHitID: BibleSearchHit.ID?
    @FocusState private var fieldFocused: Bool

    init(target: ReaderSearchTarget, theme: ReaderTheme, navigate: @escaping (ReaderRoute) -> Void, onBack: (() -> Void)? = nil) {
        self.target = target
        self.theme = theme
        self.navigate = navigate
        self.onBack = onBack
        _query = State(initialValue: target.query)
    }

    private var service: any BibleSearching { (bible as? any BibleSearching) ?? LocalBibleService.shared }
    private var counts: [String: Int] {
        DailyReadRule.counted(reads).reduce(into: [:]) {
            $0["\($1.bookID).\($1.chapterNumber)", default: 0] += 1
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            SearchHeader(query: $query, focused: $fieldFocused, theme: theme,
                         back: { if let onBack { onBack() } else { dismiss() } }, submit: submit,
                         wide: isWide, done: { dismiss() })
                .padding(.horizontal, 20).padding(.top, 12)
            if model.hasSubmitted && (!model.hits.isEmpty || model.isLoading || model.showsFallback || model.scope != .all) {
                SearchFilters(model: model, theme: theme, select: {
                    scrolledByReader = false
                    model.selectScope($0, service: service)
                })
                    .padding(.horizontal, 20).padding(.top, 16)
            }
            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if model.showsFallback {
                        SearchFallbackBanner(translation: model.requestedTranslation, theme: theme,
                                             retry: { model.submit(model.query, translation: model.requestedTranslation, service: service, scope: model.scope) },
                                             keep: { model.keepASV() })
                            .padding(.top, 16)
                    }
                    if model.isLoading && model.hits.isEmpty {
                        ProgressView("Searching…")
                            .font(ReaderFonts.ui(16)).tint(theme.text)
                            .frame(maxWidth: .infinity).padding(.top, 70)
                    } else if model.visibleHits.isEmpty {
                        if model.canShowNoResults {
                            SearchEmptyView(query: model.query, theme: theme, submit: searchSuggestion)
                                .padding(.top, 70)
                        } else {
                            Text(model.callLimitReached ? "Type more words to narrow the search" : "Scroll to keep searching")
                                .font(ReaderFonts.ui(16)).foregroundStyle(theme.secondary)
                                .frame(maxWidth: .infinity).padding(.top, 70)
                        }
                        if model.nextPage != nil {
                            Color.clear.frame(height: 1)
                                .onAppear { if scrolledByReader { model.loadMore(service: service) } }
                        }
                    } else {
                        SearchResultsList(model: model, counts: counts, theme: theme, highlighted: highlightedHitID, navigate: open)
                        if model.isLoading {
                            ProgressView().tint(theme.text).frame(maxWidth: .infinity).padding(16)
                        }
                        if model.nextPage != nil {
                            Color.clear.frame(height: 1)
                                .onAppear { if scrolledByReader { model.loadMore(service: service) } }
                        }
                        if model.callLimitReached {
                            Text("Type more words to narrow the search")
                                .font(ReaderFonts.ui(16)).foregroundStyle(theme.secondary).padding(.top, 20)
                        }
                        if !model.translation.isBuiltIn {
                            SearchNotice(translation: model.translation, theme: theme)
                                .padding(.horizontal, 4).padding(.top, 28).padding(.bottom, 24)
                        }
                    }
                }
                .padding(.horizontal, 20).padding(.bottom, 28)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.always)
            .onScrollPhaseChange { _, phase in
                scrolledByReader = phase == .interacting || phase == .decelerating
                if phase == .interacting && model.visibleHits.isEmpty {
                    model.loadMore(service: service)
                }
            }
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y > 0 && geometry.contentOffset.y + geometry.containerSize.height >= geometry.contentSize.height - 100
            } action: { _, atEnd in
                if atEnd && scrolledByReader { model.loadMore(service: service) }
            }
            .shortcuts([(Shortcuts.resultDown, { moveHighlight(1, proxy: proxy) }),
                        (Shortcuts.resultUp, { moveHighlight(-1, proxy: proxy) }),
                        (Shortcuts.openResult, openHighlighted)],
                       enabled: !model.visibleHits.isEmpty && (highlightedHitID != nil || !fieldFocused))
            }
        }
        .foregroundStyle(theme.text).tint(theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.page.ignoresSafeArea())
        .preferredColorScheme(theme.colorScheme)
        .task { submit() }
        .onChange(of: query) { _, value in
            highlightedHitID = nil
            let shouldSubmit = suggestedQuery == value
            suggestedQuery = nil
            if shouldSubmit { submit() } else { model.fieldChanged(value) }
        }
        .onDisappear { model.cancel() }
    }

    private func submit() {
        fieldFocused = false
        scrolledByReader = false
        if let route = BibleReferenceParser.resolved(query, translation: target.translation) {
            open(route)
        } else if BibleReferenceParser.isReference(query) {
            model.noReferenceResults(query, translation: target.translation)
        } else {
            model.submit(query, translation: target.translation, service: service)
        }
    }

    /// ↑ and ↓ move through the results; Return opens the one marked. The field lets go of the keyboard first.
    private func moveHighlight(_ delta: Int, proxy: ScrollViewProxy) {
        let hits = model.visibleHits
        guard !hits.isEmpty else { return }
        fieldFocused = false
        let current = hits.firstIndex { $0.id == highlightedHitID }
        let next = SearchKeyMove.index(current: current, delta: delta, count: hits.count)
        highlightedHitID = hits[next].id
        withAnimation(.easeOut(duration: 0.15)) { proxy.scrollTo(hits[next].id, anchor: .center) }
    }

    private func openHighlighted() {
        guard let hit = model.visibleHits.first(where: { $0.id == highlightedHitID }) else { return }
        open(ReaderRoute(reference: ChapterRef(bookID: hit.bookID, chapter: hit.chapter), verse: hit.verse))
    }

    private func searchSuggestion(_ value: String) {
        if query == value {
            submit()
        } else {
            // Submit from the field's change handler, rather than racing a new task against it.
            suggestedQuery = value
            query = value
        }
    }

    private func open(_ route: ReaderRoute) { dismiss(); navigate(route) }
}

private struct SearchHeader: View {
    @Binding var query: String
    let focused: FocusState<Bool>.Binding
    let theme: ReaderTheme
    let back: () -> Void
    let submit: () -> Void
    var wide = false
    var done: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 10) {
            if !wide {
            Button(action: back) {
                Image(systemName: "chevron.left").font(.system(size: 20, weight: .bold))
                    .frame(width: 44, height: 44).background(theme.chip, in: Circle())
            }
            .buttonStyle(.plain).accessibilityLabel("Back")
            }
            TextField("", text: $query, prompt: Text("Search the Bible").foregroundStyle(theme.secondary))
                .font(ReaderFonts.ui(17, weight: .semibold)).focused(focused)
                .textInputAutocapitalization(.never).autocorrectionDisabled().submitLabel(.search)
                .onSubmit(submit).accessibilityLabel("Search the Bible")
                .padding(.horizontal, 16).frame(height: 48)
                .background(theme.card, in: Capsule())
                .overlay { Capsule().strokeBorder(theme.text, lineWidth: 2) }
            if wide {
                Button("Done") { done?() }.buttonStyle(ReaderPillButtonStyle(theme: theme, filled: false))
            }
        }
    }
}

private struct SearchFilters: View {
    @Bindable var model: BibleSearchModel
    let theme: ReaderTheme
    let select: (BibleSearchScope) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(BibleSearchScope.allCases) { scope in
                Button { select(scope) } label: {
                    Text(scope.rawValue).font(ReaderFonts.ui(14, weight: .semibold))
                        .padding(.horizontal, 14).padding(.vertical, 9)
                        .foregroundStyle(model.scope == scope ? theme.onText : theme.text)
                        .background(model.scope == scope ? theme.text : theme.chip, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(model.scope == scope ? .isSelected : [])
            }
            Text(model.translation.abbreviation).font(ReaderFonts.ui(14, weight: .black))
                .padding(.horizontal, 14).padding(.vertical, 9)
                .background(theme.chip, in: Capsule()).accessibilityLabel("Searched \(model.translation.abbreviation)")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Where the arrow keys land in a list of results; stops at both ends.
nonisolated enum SearchKeyMove {
    static func index(current: Int?, delta: Int, count: Int) -> Int {
        guard count > 0 else { return 0 }
        guard let current else { return delta >= 0 ? 0 : count - 1 }
        return min(max(current + delta, 0), count - 1)
    }
}

private struct SearchResultsList: View {
    let model: BibleSearchModel
    let counts: [String: Int]
    let theme: ReaderTheme
    var highlighted: BibleSearchHit.ID? = nil
    let navigate: (ReaderRoute) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(model.countLabel.uppercased())
                .font(ReaderFonts.ui(13, weight: .semibold)).tracking(1.6)
                .foregroundStyle(theme.secondary)
                .padding(.horizontal, 4).padding(.top, 20).padding(.bottom, 10)
            LazyVStack(spacing: 10) {
                ForEach(model.visibleHits) { hit in
                    SearchResultRow(hit: hit, query: model.query, count: counts["\(hit.bookID).\(hit.chapter)", default: 0],
                                    theme: theme) {
                        navigate(ReaderRoute(reference: ChapterRef(bookID: hit.bookID, chapter: hit.chapter), verse: hit.verse))
                    }
                    .overlay { if hit.id == highlighted { RoundedRectangle(cornerRadius: 22).stroke(theme.text, lineWidth: 2.5) } }
                    .id(hit.id)
                }
            }
        }
    }


}

private struct SearchResultRow: View {
    let hit: BibleSearchHit
    let query: String
    let count: Int
    let theme: ReaderTheme
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(reference).font(ReaderFonts.ui(15, weight: .black))
                    Spacer()
                    Circle().fill(Color(hex: SeedToHarvest(count: count).fillHex()))
                        .frame(width: 10, height: 10)
                        .accessibilityLabel(SeedToHarvest(count: count).title)
                }
                SearchResultText(text: hit.text, query: query, theme: theme).readerBleed()
            }
            .padding(.horizontal, 18).padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.card, in: RoundedRectangle(cornerRadius: 22))
            .contentShape(RoundedRectangle(cornerRadius: 22))
        }
        .buttonStyle(.plain)
        .pointerHover(cornerRadius: 22)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the chapter at this verse")
    }

    private var reference: String {
        let book = BibleCatalog.book(id: hit.bookID)
        return "\(hit.bookID == "psalms" ? "Psalm" : book?.name ?? "") \(hit.chapter):\(hit.verse)"
    }
}

private struct SearchNotice: View {
    let translation: BibleTranslation
    let theme: ReaderTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(BibleNotices.notice(for: translation))
            if translation == .esv, let url = URL(string: "https://www.esv.org") {
                Link("esv.org", destination: url).fontWeight(.bold).underline()
            }
        }
        .font(ReaderFonts.ui(12.5)).lineSpacing(3).foregroundStyle(theme.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    ReaderSearchView(target: ReaderSearchTarget(query: "light", translation: .asv), theme: .cream, navigate: { _ in })
        .modelContainer(for: ChapterRead.self, inMemory: true)
}
