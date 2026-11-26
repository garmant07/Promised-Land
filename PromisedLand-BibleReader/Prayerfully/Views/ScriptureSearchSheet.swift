import SwiftUI

struct ScriptureSearchSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme
    @State private var queryText: String
    @State private var selectedTranslation: ScriptureTranslation
    @State private var selectedMode: ScriptureSelectorMode = .browse
    @State private var selectedBook: ScriptureBook?
    @State private var passage: ScriptureVersePassage?
    @State private var activePassageReference: String?
    @State private var searchResponse: ScriptureSearchResponse?
    @State private var selectedVerseNumbers: Set<Int> = []
    @State private var errorMessage: String?
    @State private var isLoading = false
    @State private var lookupTask: Task<Void, Never>?
    @State private var lastLookupRequest: ScriptureLookupRequest?
    @State private var pendingSelections: [SavedPromiseScriptureSelection] = []
    @State private var showsMultiSelectionConfirmation = false
    @State private var navigationPath: [ScriptureSearchDestination] = []
    @FocusState private var isQueryFocused: Bool

    let selectionMode: ScriptureSearchSelectionMode
    let addPromiseFlow: PromiseComposerFlowState?
    let addPromisePlacementScreen: ((PromiseComposerFlowState, @escaping () -> Void) -> AnyView)?
    let onConfirm: ([SavedPromiseScriptureSelection]) -> Void

    init(
        initialSelection: SavedPromiseScriptureSelection? = nil,
        selectionMode: ScriptureSearchSelectionMode = .multiple,
        addPromiseFlow: PromiseComposerFlowState? = nil,
        addPromisePlacementScreen: ((PromiseComposerFlowState, @escaping () -> Void) -> AnyView)? = nil,
        onConfirm: @escaping ([SavedPromiseScriptureSelection]) -> Void
    ) {
        _queryText = State(initialValue: initialSelection?.referenceDisplay ?? "")
        if let code = initialSelection?.translationCode,
           let translation = try? ScriptureTranslation(code: code) {
            _selectedTranslation = State(initialValue: translation)
        } else {
            _selectedTranslation = State(initialValue: .esv)
        }
        self.selectionMode = selectionMode
        self.addPromiseFlow = addPromiseFlow
        self.addPromisePlacementScreen = addPromisePlacementScreen
        self.onConfirm = onConfirm
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if passage != nil, selectedMode == .search {
                        ScripturePassageSearchBar(
                            queryText: $queryText,
                            selectedTranslation: $selectedTranslation,
                            isLoading: isLoading,
                            lookupNow: lookupNow
                        )
                    } else {
                        selectorControls
                    }

                    if let errorMessage {
                        VStack(alignment: .leading, spacing: 8) {
                            PrayerfullyInlineErrorBanner(message: errorMessage, autoDismissDelay: .seconds(60)) {
                                self.errorMessage = nil
                            }
                            Button("Try again") {
                                retryLastSearch()
                            }
                            .buttonStyle(QuietButtonStyle(tint: PrayerfullyTheme.primaryButtonBackground(scheme), filled: false))
                        }
                        .transition(.opacity)
                    }

                    if let passage {
                        ScripturePassageSelectionArea(
                            passage: passage,
                            selectedVerseNumbers: selectedVerseNumbers,
                            toggleVerse: toggleVerse
                        )
                    } else {
                        switch selectedMode {
                        case .browse:
                            browseContent
                        case .search:
                            searchContent
                        }
                    }
                }
                .padding(24)
                .padding(.bottom, passage == nil ? 32 : 132)
            }
            .safeAreaInset(edge: .bottom) {
                if passage != nil {
                    selectionFooter
                } else if showsSearchResultsKeyboardInset {
                    Color.clear
                        .frame(height: 24)
                        .allowsHitTesting(false)
                }
            }
            .navigationTitle(navigationTitle)
            .prayerfullyInlineNavigationTitle()
            .scrollDismissesKeyboard(scrollDismissesKeyboardMode)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(canGoBack ? "Back" : "Cancel") {
                        canGoBack ? goBack() : dismiss()
                    }
                }
                if canGoBack {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
            }
            .confirmationDialog(
                "Create multiple promises?",
                isPresented: $showsMultiSelectionConfirmation,
                titleVisibility: .visible
            ) {
                Button("Create \(pendingSelections.count) Promises") {
                    finish(with: pendingSelections)
                }
                Button("Cancel", role: .cancel) {
                    pendingSelections = []
                }
            } message: {
                Text(multiSelectionMessage)
            }
            .navigationDestination(for: ScriptureSearchDestination.self) { destination in
                switch destination {
                case .addPromisePlacement:
                    if let addPromiseFlow, let addPromisePlacementScreen {
                        addPromisePlacementScreen(addPromiseFlow) { dismiss() }
                    }
                }
            }
            .prayerfullyBackground()
        }
        .onChange(of: queryText) { _, _ in
            guard selectedMode == .search, passage == nil else { return }
            scheduleLookup()
        }
        .onChange(of: selectedTranslation) { _, _ in
            if let activePassageReference {
                lookupTask?.cancel()
                fetchPassage(reference: activePassageReference, source: passageSource)
            } else if selectedMode == .search {
                scheduleLookup()
            }
        }
        .onDisappear {
            lookupTask?.cancel()
        }
    }

    private var selectorControls: some View {
        SacredCard {
            VStack(alignment: .leading, spacing: 16) {
                Picker("Selector mode", selection: $selectedMode) {
                    ForEach(ScriptureSelectorMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("Scripture selector mode")
                .onChange(of: selectedMode) { _, mode in
                    handleModeChange(mode)
                }

                Picker("Translation", selection: $selectedTranslation) {
                    ForEach(ScriptureTranslation.allCases, id: \.self) { translation in
                        Text(translation.rawValue).tag(translation)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("Translation")
            }
        }
    }

    @ViewBuilder
    private var browseContent: some View {
        if let selectedBook {
            ScriptureChapterGrid(book: selectedBook) { chapter in
                openChapter(book: selectedBook, chapter: chapter)
            }
        } else {
            ScriptureBookBrowser { book in
                withAnimation(PrayerfullyTheme.Motion.gentleEase) {
                    selectedBook = book
                    errorMessage = nil
                }
            }
        }
    }

    private var searchContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            ScriptureSearchFieldsCard(
                queryText: $queryText,
                isQueryFocused: $isQueryFocused,
                isLoading: isLoading,
                applyBookSuggestion: applyBookSuggestion,
                lookupNow: lookupNow
            )

            ScriptureSearchResultsArea(
                searchResponse: searchResponse,
                translationCode: selectedTranslation.rawValue,
                isLoading: isLoading,
                openSearchResult: openSearchResult
            )
        }
    }

    private var showsSearchResultsKeyboardInset: Bool {
        selectedMode == .search && passage == nil && searchResponse != nil
    }

    private var scrollDismissesKeyboardMode: ScrollDismissesKeyboardMode {
        showsSearchResultsKeyboardInset ? .interactively : .never
    }

    private var navigationTitle: String {
        if let passage {
            return passage.reference
        }
        if let selectedBook, selectedMode == .browse {
            return selectedBook.name
        }
        return selectedMode == .browse ? "Select Book" : "Search Scripture"
    }

    private var canGoBack: Bool {
        passage != nil || selectedBook != nil
    }

    private var passageSource: ScripturePassageSource {
        selectedMode == .browse ? .browse : .search
    }

    private var selectionFooter: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(selectionSummary)
                .font(.caption.weight(.semibold))
                .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 10) {
                Button("Clear") {
                    selectedVerseNumbers = []
                }
                .buttonStyle(QuietButtonStyle(tint: PrayerfullyTheme.primaryButtonBackground(scheme), filled: false))
                .disabled(selectedVerseNumbers.isEmpty)

                Button {
                    confirmSelection()
                } label: {
                    Label("Confirm", systemImage: "checkmark")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(QuietButtonStyle(tint: PrayerfullyTheme.primaryButtonBackground(scheme), filled: true))
                .disabled(selectedVerseNumbers.isEmpty)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
        .padding(.bottom, 16)
        .background(.ultraThinMaterial)
    }

    private var selectedRuns: [ScriptureVerseRun] {
        ScriptureVerseRun.contiguousRuns(from: selectedVerseNumbers)
    }

    private var selectedReferenceDisplay: String? {
        guard let passage, !selectedRuns.isEmpty else { return nil }
        let baseReference = ScriptureReferenceRunFormatter.baseReference(from: passage.reference)
        return ScriptureReferenceDisplayFormatter.reference(base: baseReference, runs: selectedRuns)
    }

    private var selectionSummary: String {
        guard let selectedReferenceDisplay else { return "No verses selected" }
        return "\(selectedReferenceDisplay) selected"
    }

    private var multiSelectionMessage: String {
        "This will create \(pendingSelections.count) promises: \(selectedReferenceDisplay ?? "")"
    }
}

private extension ScriptureSearchSheet {
    private func handleModeChange(_ mode: ScriptureSelectorMode) {
        lookupTask?.cancel()
        errorMessage = nil
        passage = nil
        activePassageReference = nil
        selectedVerseNumbers = []
        if mode == .browse {
            searchResponse = nil
            isQueryFocused = false
        } else {
            selectedBook = nil
            scheduleLookup()
        }
    }

    private func goBack() {
        lookupTask?.cancel()
        errorMessage = nil
        isLoading = false
        selectedVerseNumbers = []
        if passage != nil {
            passage = nil
            activePassageReference = nil
            return
        }
        if selectedBook != nil {
            selectedBook = nil
        }
    }

    private func openChapter(book: ScriptureBook, chapter: Int) {
        let reference = "\(book.name) \(chapter)"
        fetchPassage(reference: reference, source: .browse)
    }

    private func scheduleLookup() {
        lookupTask?.cancel()
        let query = queryText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            isLoading = false
            errorMessage = nil
            passage = nil
            activePassageReference = nil
            searchResponse = nil
            selectedVerseNumbers = []
            return
        }

        lookupTask = Task {
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled else { return }
            await MainActor.run { performLookup(query) }
        }
    }

    private func lookupNow() {
        lookupTask?.cancel()
        let query = queryText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }
        performLookup(query)
    }

    private func applyBookSuggestion(_ suggestion: ScriptureBookSuggestion) {
        queryText = "\(suggestion.book.name) "
        passage = nil
        activePassageReference = nil
        selectedVerseNumbers = []
        isQueryFocused = true
    }

    private func performLookup(_ rawQuery: String) {
        isLoading = true
        errorMessage = nil
        activePassageReference = nil
        selectedVerseNumbers = []

        switch ScriptureSearchReferenceParser.inputMode(for: rawQuery) {
        case .reference(let normalizedReference):
            fetchPassage(reference: normalizedReference, source: .search)
        case .keyword:
            passage = nil
            lookupTask = Task { await searchKeyword(rawQuery) }
        }
    }

    private func fetchPassage(reference: String, source: ScripturePassageSource) {
        lookupTask?.cancel()
        isLoading = true
        errorMessage = nil
        activePassageReference = reference
        lastLookupRequest = .passage(reference: reference, source: source)
        if source == .browse {
            searchResponse = nil
        }
        lookupTask = Task { await loadPassage(reference: reference, source: source) }
    }

    private func loadPassage(reference: String, source: ScripturePassageSource) async {
        do {
            try ScriptureReferenceNormalizer.validateLookupSize(reference, maxVerses: 500)
            let translationCode = selectedTranslation.rawValue
            let fetchedPassage = try await ScriptureSearchNetworkHandling.withOneRetry {
                try await ScriptureProviderRouter.shared.fetchVersePassage(
                    canonicalRef: reference,
                    translation: translationCode
                )
            }
            await MainActor.run {
                passage = fetchedPassage
                selectedVerseNumbers = []
                if source == .browse {
                    searchResponse = nil
                }
                isLoading = false
            }
        } catch {
            if ScriptureSearchNetworkHandling.failure(for: error) == .cancelled { return }
            await MainActor.run {
                if passage == nil {
                    activePassageReference = nil
                }
                if source == .browse {
                    searchResponse = nil
                }
                errorMessage = ScriptureSearchErrorMessage.message(for: error, mode: .reference)
                isLoading = false
            }
        }
    }

    private func searchKeyword(_ keyword: String) async {
        do {
            await MainActor.run {
                lastLookupRequest = .keyword(keyword)
            }
            let translationCode = selectedTranslation.rawValue
            let response = try await ScriptureSearchNetworkHandling.withOneRetry {
                try await ScriptureProviderRouter.shared.search(
                    query: keyword,
                    translation: translationCode
                )
            }
            await MainActor.run {
                passage = nil
                activePassageReference = nil
                searchResponse = response
                isLoading = false
            }
        } catch {
            if ScriptureSearchNetworkHandling.failure(for: error) == .cancelled { return }
            await MainActor.run {
                passage = nil
                activePassageReference = nil
                errorMessage = ScriptureSearchErrorMessage.message(for: error, mode: .keyword)
                isLoading = false
            }
        }
    }

    private func openSearchResult(_ result: ScriptureSearchResult) {
        fetchPassage(reference: result.reference, source: .search)
    }

    private func retryLastSearch() {
        errorMessage = nil
        switch lastLookupRequest {
        case .passage(let reference, let source):
            fetchPassage(reference: reference, source: source)
        case .keyword(let keyword):
            performLookup(keyword)
        case nil:
            lookupNow()
        }
    }

    private func toggleVerse(_ verseNumber: Int) {
        if selectedVerseNumbers.contains(verseNumber) {
            selectedVerseNumbers.remove(verseNumber)
            return
        }

        switch selectionMode {
        case .multiple:
            selectedVerseNumbers.insert(verseNumber)
        case .single:
            guard let minSelected = selectedVerseNumbers.min(), let maxSelected = selectedVerseNumbers.max() else {
                selectedVerseNumbers = [verseNumber]
                return
            }
            if verseNumber == minSelected - 1 || verseNumber == maxSelected + 1 {
                selectedVerseNumbers.insert(verseNumber)
            } else {
                selectedVerseNumbers = [verseNumber]
            }
        }
    }

    private func confirmSelection() {
        guard let passage else { return }
        let baseReference = ScriptureReferenceRunFormatter.baseReference(from: passage.reference)
        let selections = selectedRuns.map { run in
            let reference = ScriptureReferenceRunFormatter.reference(base: baseReference, run: run)
            return SavedPromiseScriptureSelection(
                referenceDisplay: reference,
                translationCode: passage.translationCode,
                canonicalRef: reference
            )
        }
        guard !selections.isEmpty else { return }

        if selectionMode == .multiple, selections.count > 1 {
            pendingSelections = selections
            showsMultiSelectionConfirmation = true
        } else {
            finish(with: [selections[0]])
        }
    }

    private func finish(with selections: [SavedPromiseScriptureSelection]) {
        if let addPromiseFlow, addPromisePlacementScreen != nil {
            addPromiseFlow.handleScriptureSelections(selections)
            navigationPath.append(.addPromisePlacement)
        } else {
            onConfirm(selections)
            dismiss()
        }
    }
}

private enum ScriptureSearchDestination: Hashable {
    case addPromisePlacement
}

private struct ScriptureBookBrowser: View {
    @Environment(\.colorScheme) private var scheme
    let onSelect: (ScriptureBook) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            testamentSection(.old)
            testamentSection(.new)
        }
    }

    private func testamentSection(_ testament: ScriptureBook.Testament) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(testament.rawValue)
                .font(.caption.weight(.semibold))
                .foregroundStyle(PrayerfullyTheme.inactiveText(scheme))
                .textCase(.uppercase)
                .tracking(0.8)

            VStack(spacing: 8) {
                ForEach(ScriptureCanon.books(in: testament)) { book in
                    Button {
                        onSelect(book)
                    } label: {
                        HStack(spacing: 14) {
                            Text("\(book.order)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                                .frame(width: 28, alignment: .trailing)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(book.name)
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                                Text("\(book.chapterCount) chapter\(book.chapterCount == 1 ? "" : "s")")
                                    .font(.caption)
                                    .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                            }

                            Spacer(minLength: 0)

                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(bookRowBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(PrayerfullyTheme.secondaryText(scheme).opacity(scheme == .dark ? 0.16 : 0.12), lineWidth: 1)
                        }
                        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(book.name), \(book.chapterCount) chapters")
                }
            }
        }
    }

    private var bookRowBackground: Color {
        scheme == .dark
            ? PrayerfullyTheme.Palette.darkElevated.opacity(0.68)
            : PrayerfullyTheme.Palette.softCloud.opacity(0.76)
    }
}

private struct ScriptureChapterGrid: View {
    @Environment(\.colorScheme) private var scheme
    let book: ScriptureBook
    let onSelect: (Int) -> Void

    private let columns = [
        GridItem(.adaptive(minimum: 58), spacing: 10)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Choose a chapter")
                .font(.caption.weight(.semibold))
                .foregroundStyle(PrayerfullyTheme.inactiveText(scheme))
                .textCase(.uppercase)
                .tracking(0.8)

            LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                ForEach(1...book.chapterCount, id: \.self) { chapter in
                    Button {
                        onSelect(chapter)
                    } label: {
                        Text("\(chapter)")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .background(chapterBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(PrayerfullyTheme.Palette.prayerBlue.opacity(scheme == .dark ? 0.34 : 0.24), lineWidth: 1)
                            }
                            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(book.name) chapter \(chapter)")
                }
            }
        }
    }

    private var chapterBackground: Color {
        scheme == .dark
            ? PrayerfullyTheme.Palette.darkElevated.opacity(0.74)
            : PrayerfullyTheme.Palette.prayerfullyWhite.opacity(0.96)
    }
}

private struct ScriptureSearchResultsArea: View {
    @Environment(\.colorScheme) private var scheme
    let searchResponse: ScriptureSearchResponse?
    let translationCode: String
    let isLoading: Bool
    let openSearchResult: (ScriptureSearchResult) -> Void

    var body: some View {
        SacredCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 8) {
                    Text("Results in \(translationCode)")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                        .fixedSize(horizontal: false, vertical: true)

                    if isLoading {
                        ProgressView()
                            .controlSize(.small)
                            .accessibilityLabel("Searching Scripture")
                    }
                }

                if let searchResponse {
                    searchResultsContent(searchResponse)
                        .opacity(isLoading ? 0.5 : 1)
                } else {
                    Color.clear
                        .frame(height: 1)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    private func searchResultsContent(_ response: ScriptureSearchResponse) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(response.results) { result in
                    searchResultButton(result)
                }
            }

            if !response.copyrightNotice.isEmpty {
                ScriptureCopyrightDisclosure(notice: response.copyrightNotice)
            }
        }
    }

    private func searchResultButton(_ result: ScriptureSearchResult) -> some View {
        Button {
            openSearchResult(result)
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(result.reference)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                        .fixedSize(horizontal: false, vertical: true)

                    Text(result.translationCode)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                }

                Text(result.text)
                    .font(.system(.body, design: .serif, weight: .regular))
                    .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                    .lineSpacing(4)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(resultBackground, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(PrayerfullyTheme.secondaryText(scheme).opacity(scheme == .dark ? 0.18 : 0.12), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open \(result.reference)")
    }

    private var resultBackground: Color {
        scheme == .dark
            ? PrayerfullyTheme.Palette.darkElevated.opacity(0.64)
            : PrayerfullyTheme.Palette.softCloud.opacity(0.72)
    }
}

private struct ScriptureBookAutocompleteRow: View {
    @Environment(\.colorScheme) private var scheme
    let suggestions: [ScriptureBookSuggestion]
    let applySuggestion: (ScriptureBookSuggestion) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(suggestions) { suggestion in
                    Button {
                        applySuggestion(suggestion)
                    } label: {
                        Text(suggestion.book.name)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                            .padding(.horizontal, 12)
                            .frame(minHeight: 32)
                            .background(
                                PrayerfullyTheme.Palette.prayerBlue.opacity(scheme == .dark ? 0.16 : 0.12),
                                in: Capsule()
                            )
                            .overlay {
                                Capsule()
                                    .stroke(PrayerfullyTheme.Palette.prayerBlue.opacity(0.32), lineWidth: 1)
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Use \(suggestion.book.name)")
                }
            }
            .padding(.vertical, 1)
        }
        .accessibilityLabel("Book suggestions")
    }
}

private struct ScriptureSearchFieldsCard: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var queryText: String
    @FocusState.Binding var isQueryFocused: Bool
    let isLoading: Bool
    let applyBookSuggestion: (ScriptureBookSuggestion) -> Void
    let lookupNow: () -> Void

    var body: some View {
        SacredCard {
            VStack(alignment: .leading, spacing: 18) {
                TextField("John 3:16 or do not be anxious", text: $queryText, axis: .vertical)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                    .textInputAutocapitalization(.words)
                    .disableAutocorrection(true)
                    .focused($isQueryFocused)
                    .id("scripture-search-query-field")
                    .accessibilityLabel("Search Scripture")
                    .onSubmit(lookupNow)

                ScriptureBookAutocompleteRow(
                    suggestions: ScriptureBookAutocomplete.suggestions(for: queryText),
                    applySuggestion: applyBookSuggestion
                )
                .frame(height: 34)

                Button(action: lookupNow) {
                    HStack(spacing: 8) {
                        if isLoading {
                            ProgressView()
                                .tint(PrayerfullyTheme.primaryButtonForeground(scheme))
                        } else {
                            Image(systemName: "magnifyingglass")
                                .accessibilityHidden(true)
                        }
                        Text(isLoading ? "Searching" : "Search Scripture")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(QuietButtonStyle(tint: PrayerfullyTheme.primaryButtonBackground(scheme), filled: true))
                .disabled(isLoading || queryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel("Search Scripture")
            }
            .frame(height: 154, alignment: .top)
        }
    }
}

private struct ScripturePassageSearchBar: View {
    @Environment(\.colorScheme) private var scheme
    @Binding var queryText: String
    @Binding var selectedTranslation: ScriptureTranslation
    @State private var textSelection: TextSelection?
    @FocusState private var isFocused: Bool
    let isLoading: Bool
    let lookupNow: () -> Void

    var body: some View {
        SacredCard {
            VStack(alignment: .leading, spacing: 12) {
                Picker("Translation", selection: $selectedTranslation) {
                    ForEach(ScriptureTranslation.allCases, id: \.self) { translation in
                        Text(translation.rawValue).tag(translation)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("Translation")

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                        .accessibilityHidden(true)

                    TextField(
                        "Search Scripture",
                        text: $queryText,
                        selection: $textSelection
                    )
                    .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                    .textInputAutocapitalization(.words)
                    .disableAutocorrection(true)
                    .focused($isFocused)
                    .submitLabel(.search)
                    .onSubmit(lookupNow)

                    if isLoading {
                        ProgressView()
                            .controlSize(.small)
                            .accessibilityLabel("Searching Scripture")
                    } else if !queryText.isEmpty {
                        Button {
                            queryText = ""
                            isFocused = true
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                                .frame(width: 44, height: 44)
                                .contentShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Clear search")
                    }
                }
                .padding(.leading, 12)
                .frame(minHeight: 48)
                .background(
                    PrayerfullyTheme.elevatedSurface(scheme),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(PrayerfullyTheme.secondaryText(scheme).opacity(0.14), lineWidth: 1)
                }
                .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .onChange(of: isFocused) { _, focused in
            guard focused else { return }
            textSelection = TextSelection(range: queryText.startIndex..<queryText.endIndex)
        }
    }
}

private struct ScripturePassageSelectionArea: View {
    @Environment(\.colorScheme) private var scheme
    let passage: ScriptureVersePassage
    let selectedVerseNumbers: Set<Int>
    let toggleVerse: (Int) -> Void

    var body: some View {
        SacredCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("\(passage.reference) \(passage.translationCode)")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 10) {
                    ForEach(passage.verses) { verse in
                        verseButton(verse)
                    }
                }

                ScriptureCopyrightDisclosure(notice: passage.copyrightNotice)
            }
        }
    }

    private func verseButton(_ verse: ScriptureVerse) -> some View {
        let isSelected = selectedVerseNumbers.contains(verse.number)
        return Button {
            toggleVerse(verse.number)
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text("\(verse.number)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                    .frame(width: 28, alignment: .trailing)

                Text(verse.text)
                    .font(.system(.body, design: .serif, weight: .regular))
                    .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                    .lineSpacing(4)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                PrayerfullyTheme.Palette.prayerBlue.opacity(isSelected ? 0.18 : 0),
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(PrayerfullyTheme.Palette.prayerBlue.opacity(isSelected ? 0.7 : 0.12), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Verse \(verse.number)")
        .accessibilityValue(isSelected ? "Selected" : "Not selected")
    }
}

enum ScriptureSearchSelectionMode: Sendable {
    case multiple
    case single
}

private enum ScriptureSelectorMode: String, CaseIterable, Identifiable {
    case browse = "Browse"
    case search = "Search"

    var id: String { rawValue }
}

private enum ScripturePassageSource {
    case browse
    case search
}

private enum ScriptureLookupRequest {
    case passage(reference: String, source: ScripturePassageSource)
    case keyword(String)
}

private enum ScriptureSearchInputMode {
    case reference
    case keyword
}

private enum ScriptureSearchReferenceParser {
    enum ParsedInput {
        case reference(String)
        case keyword
    }

    static func inputMode(for query: String) -> ParsedInput {
        guard let normalizedReference = try? normalizedReference(from: query) else {
            return .keyword
        }
        return .reference(normalizedReference)
    }

    private static func normalizedReference(from reference: String) throws -> String {
        let displayReference = try ScriptureReferenceNormalizer.displayReference(from: reference)
        guard containsReferenceNumber(displayReference) else {
            throw ScriptureServiceError.invalidReference(displayReference)
        }
        _ = try ScriptureReferenceNormalizer.apiBiblePassageID(from: displayReference)
        return displayReference
    }

    private static func containsReferenceNumber(_ reference: String) -> Bool {
        reference.range(of: #"\b\d+(:\d+)?\b"#, options: .regularExpression) != nil
    }
}

private enum ScriptureSearchErrorMessage {
    static func message(for error: Error, mode: ScriptureSearchInputMode) -> String {
        if let networkMessage = ScriptureSearchNetworkHandling.failure(for: error).message,
           error is URLError || error is CancellationError || (error as? ScriptureServiceError) == .networkUnavailable {
            return networkMessage
        }
        if let scriptureError = error as? ScriptureServiceError {
            switch scriptureError {
            case .networkUnavailable:
                return "The network is unavailable. Check your connection and try again."
            case .rateLimited:
                return "The Scripture provider is rate limited right now. Try again shortly."
            case .notFound:
                return mode == .keyword
                    ? "No verses were found for that search. Try another word or phrase."
                    : "That Scripture reference was not found. Check the reference and try again."
            case .invalidReference(_), .emptyReference:
                return mode == .keyword
                    ? "Enter a word or phrase to search Scripture."
                    : "Enter a reference like John 3:16 or Psalm 23."
            default:
                return scriptureError.localizedDescription
            }
        }
        return mode == .keyword
            ? "Scripture search could not be loaded. Try again."
            : "Scripture could not be loaded. Try again."
    }
}

struct ScriptureVerseRun: Hashable {
    let start: Int
    let end: Int

    static func contiguousRuns(from verseNumbers: Set<Int>) -> [ScriptureVerseRun] {
        let sortedNumbers = verseNumbers.sorted()
        guard let first = sortedNumbers.first else { return [] }

        var runs: [ScriptureVerseRun] = []
        var runStart = first
        var previous = first

        for number in sortedNumbers.dropFirst() {
            if number == previous + 1 {
                previous = number
            } else {
                runs.append(ScriptureVerseRun(start: runStart, end: previous))
                runStart = number
                previous = number
            }
        }

        runs.append(ScriptureVerseRun(start: runStart, end: previous))
        return runs
    }
}

enum ScriptureReferenceRunFormatter {
    static func baseReference(from passageReference: String) -> String {
        let trimmedReference = passageReference.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let regex = try? NSRegularExpression(pattern: #"^(.+?\s+\d+)(?::.*)?$"#) else {
            return trimmedReference
        }
        let range = NSRange(trimmedReference.startIndex..<trimmedReference.endIndex, in: trimmedReference)
        guard let match = regex.firstMatch(in: trimmedReference, range: range),
              let baseRange = Range(match.range(at: 1), in: trimmedReference) else {
            return trimmedReference
        }
        return String(trimmedReference[baseRange])
    }

    static func reference(base: String, run: ScriptureVerseRun) -> String {
        if run.start == run.end {
            return "\(base):\(run.start)"
        }
        return "\(base):\(run.start)-\(run.end)"
    }
}
