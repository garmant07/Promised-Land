import Network
import Observation
import OSLog
import SwiftData
import SwiftUI
import UIKit

struct BibleJumpPicker: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    @State private var selectedBook: ScriptureBook?

    let selectedPosition: BibleChapterPosition
    let selectPosition: (BibleChapterPosition) -> Void

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 10),
        count: 2
    )
    private let chapterColumns = [GridItem(.adaptive(minimum: 52), spacing: 10)]

    var body: some View {
        NavigationStack {
            ScrollView {
                if let selectedBook {
                    chapterGrid(for: selectedBook)
                } else {
                    bookGrid
                }
            }
            .padding(.horizontal, PrayerfullyTheme.Spacing.screenHorizontal)
            .padding(.vertical, PrayerfullyTheme.Spacing.lg)
            .background(PrayerfullyTheme.appBackground(scheme))
            .navigationTitle(selectedBook?.name ?? "Choose a Book")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if selectedBook != nil {
                        Button("Books") { self.selectedBook = nil }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var bookGrid: some View {
        VStack(alignment: .leading, spacing: PrayerfullyTheme.Spacing.xl) {
            testamentSection(.old)
            testamentSection(.new)
        }
    }

    private func testamentSection(_ testament: ScriptureBook.Testament) -> some View {
        VStack(alignment: .leading, spacing: PrayerfullyTheme.Spacing.md) {
            Text(testament.rawValue)
                .font(PrayerfullyTheme.Typography.caption)
                .foregroundStyle(PrayerfullyTheme.secondaryText(scheme))
                .textCase(.uppercase)
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(ScriptureCanon.books(in: testament)) { book in
                    Button {
                        selectedBook = book
                    } label: {
                        Text(book.name)
                            .font(PrayerfullyTheme.Typography.secondaryBody.weight(.medium))
                            .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                            .lineLimit(1)
                            .minimumScaleFactor(0.9)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .padding(.horizontal, PrayerfullyTheme.Spacing.sm)
                            .background(tileBackground(isSelected: book.id == selectedPosition.book.id), in: RoundedRectangle(cornerRadius: PrayerfullyTheme.Radius.small, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func chapterGrid(for book: ScriptureBook) -> some View {
        LazyVGrid(columns: chapterColumns, spacing: 10) {
            ForEach(1...book.chapterCount, id: \.self) { chapter in
                Button {
                    let position = BibleChapterPosition(book: book, chapter: chapter)
                    selectPosition(position)
                    dismiss()
                } label: {
                    Text("\(chapter)")
                        .font(PrayerfullyTheme.Typography.body.weight(.semibold))
                        .foregroundStyle(PrayerfullyTheme.primaryText(scheme))
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(tileBackground(isSelected: book.id == selectedPosition.book.id && chapter == selectedPosition.chapter), in: RoundedRectangle(cornerRadius: PrayerfullyTheme.Radius.small, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func tileBackground(isSelected: Bool) -> Color {
        isSelected ? PrayerfullyTheme.selectionSurface(scheme) : PrayerfullyTheme.elevatedSurface(scheme)
    }
}

struct BibleTranslationSwitcher: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    let selectedTranslation: ScriptureTranslation
    let onlineAvailable: Bool
    let selectTranslation: (ScriptureTranslation) -> Void

    var body: some View {
        NavigationStack {
            List {
                Section("Available offline") {
                    ForEach([ScriptureTranslation.bsb, .kjv], id: \.self) { translation in
                        translationRow(translation, isEnabled: true)
                    }
                }

                Section("Online") {
                    ForEach([ScriptureTranslation.esv, .niv, .nlt, .csb], id: \.self) { translation in
                        translationRow(translation, isEnabled: onlineAvailable)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(PrayerfullyTheme.appBackground(scheme))
            .navigationTitle("Translation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func translationRow(_ translation: ScriptureTranslation, isEnabled: Bool) -> some View {
        Button {
            guard isEnabled else { return }
            selectTranslation(translation)
            dismiss()
        } label: {
            HStack(spacing: PrayerfullyTheme.Spacing.md) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(translation.rawValue)
                        .font(PrayerfullyTheme.Typography.body.weight(.semibold))
                    Text(isEnabled ? translation.displayName : "\(translation.displayName) - Needs connection.")
                        .font(PrayerfullyTheme.Typography.caption)
                }
                Spacer()
                if translation == selectedTranslation {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                }
            }
            .foregroundStyle(isEnabled ? PrayerfullyTheme.primaryText(scheme) : PrayerfullyTheme.inactiveText(scheme))
            .padding(.vertical, 4)
        }
        .disabled(!isEnabled)
    }
}
