import SwiftUI
import SwiftData

// MARK: - Reading history

struct StatsView: View {
    @Environment(\.appTheme) private var theme
    @ProgressQuery private var progress: GameProgress
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Whole Bible")
                            .font(.serifTitle(.title3))
                            .foregroundStyle(theme.text)
                        Text("\(Int((progress.overallFraction * 100).rounded(.down)))%")
                            .font(.system(size: 44, weight: .semibold, design: .serif))
                            .foregroundStyle(theme.accent)
                        ProgressView(value: progress.overallFraction)
                            .tint(Color.olive)
                        Text("\(progress.totalChaptersRead) of \(progress.totalChapters) chapters read at least once")
                            .font(.subheadline)
                            .foregroundStyle(theme.secondary)
                    }
                    .cardStyle()

                    HStack(spacing: 12) {
                        tile("\(progress.chaptersReadThisYear)", "chapters read this year")
                        tile("\(progress.rereads)", progress.rereads == 1 ? "reread" : "rereads")
                    }
                    HStack(spacing: 12) {
                        tile("\(progress.totalReadsThisYear)", "reads this year")
                        tile("\(progress.streak)", progress.streak == 1 ? "day streak" : "day streak")
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Most-read books")
                            .font(.serifTitle(.title3))
                            .foregroundStyle(theme.text)
                        let top = Array(progress.mostReadBooks.prefix(5))
                        if top.isEmpty {
                            Text("Nothing read yet. Your first chapter will show up here.")
                                .foregroundStyle(theme.secondary)
                        }
                        ForEach(top, id: \.book.id) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(item.book.name).font(.headline).foregroundStyle(theme.text)
                                    Spacer()
                                    Text("\(item.reads) \(item.reads == 1 ? "read" : "reads")")
                                        .font(.subheadline.monospacedDigit())
                                        .foregroundStyle(theme.secondary)
                                }
                                ProgressView(value: Double(item.reads), total: Double(max(1, top.first?.reads ?? 1)))
                                    .tint(Color.terracotta)
                            }
                        }
                    }
                    .cardStyle()
                }
                .padding(16)
            }
            .themedScreen()
            .navigationTitle("Reading history")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.tint(theme.accent)
                }
            }
        }
    }

    private func tile(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.system(.title, design: .serif).weight(.semibold).monospacedDigit())
                .foregroundStyle(theme.text)
            Text(label)
                .font(.subheadline)
                .foregroundStyle(theme.secondary)
        }
        .cardStyle()
    }
}

#Preview("Stats") {
    StatsView()
        .modelContainer(PreviewData.container)
}
