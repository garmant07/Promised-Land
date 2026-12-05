import SwiftUI
import UIKit

struct VerseCopyButton: View {
    @State private var didCopy = false

    let passage: ScriptureVersePassage?
    let selectedVerseNumbers: Set<Int>
    let controlSurface: Color
    let controlBorder: Color
    let activeTint: Color
    let shadowOpacity: Double

    var body: some View {
        Button {
            guard let passage,
                  let formattedText = ScriptureCopyFormatter.format(
                    passage: passage,
                    selectedVerseNumbers: selectedVerseNumbers
                  ) else {
                return
            }

            UIPasteboard.general.string = formattedText
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            didCopy = true
        } label: {
            ZStack {
                Image(systemName: "doc.on.doc")
                    .opacity(didCopy ? 0 : 1)

                Label("Copied", systemImage: "checkmark")
                    .font(.caption.weight(.semibold))
                    .opacity(didCopy ? 1 : 0)
            }
            .font(.body.weight(.semibold))
            .foregroundStyle(activeTint)
            .frame(width: 76, height: 36)
            .background(controlSurface, in: Capsule(style: .continuous))
            .overlay {
                Capsule(style: .continuous)
                    .stroke(controlBorder, lineWidth: 1)
            }
            .shadow(color: .black.opacity(shadowOpacity), radius: 8, x: 0, y: 2)
            .frame(height: 44)
            .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!ScriptureCopyFormatter.isValidSelection(
            in: passage,
            selectedVerseNumbers: selectedVerseNumbers
        ))
        .accessibilityLabel("Copy verses")
        .accessibilityValue(didCopy ? "Copied" : "")
        .task(id: didCopy) {
            guard didCopy else { return }
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            didCopy = false
        }
    }
}
