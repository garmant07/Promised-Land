import SwiftUI

/// The "Highlight colours" sheet (`HlPicker*`): show or hide the five presets, add up to six of
/// your own from an 18-colour grid, see each colour in all three themes, and choose whether a
/// highlight follows the verse into every translation.
struct HighlightColoursSheet: View {
    let theme: ReaderTheme
    /// iPad: shown inside the verse popover, where Done returns to the verse menu.
    var onDone: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @AppStorage(HighlightSettings.everyTranslation) private var everyTranslation = true
    @AppStorage(HighlightSettings.hiddenPresets) private var hiddenRaw = ""
    @AppStorage(HighlightSettings.customColours) private var customRaw = ""
    @State private var selected = "5B8DEF"

    private var hidden: Set<String> { Set(hiddenRaw.split(separator: ",").map(String.init)) }
    private var custom: [String] { HighlightSettings.list(customRaw) }
    private var full: Bool { custom.count >= HighlightPalette.customLimit }
    private var alreadyAdded: Bool { custom.contains(selected) || HighlightPalette.presets.contains { $0.base == selected } }
    private var addText: String {
        alreadyAdded ? "Added to your menu" : full ? "Delete one to add more" : "Add \(HighlightPalette.name(of: selected)) to my colours"
    }
    private var addIsOff: Bool { alreadyAdded || full }
    private var checkInk: Color { Color(hex: HighlightPalette.ink) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                preview
                sectionTitle("IN YOUR MENU", trailing: "Tap to show or hide").padding(.top, 18)
                menuRow.padding(.top, 10)
                sectionTitle("MAKE YOUR OWN", trailing: "\(custom.count) of \(HighlightPalette.customLimit) added").padding(.top, 18)
                grid.padding(.top, 10)
                looks.padding(.top, 14)
                Button(action: addSelected) {
                    Text(addText).font(ReaderFonts.ui(17, weight: .bold))
                        .foregroundStyle(theme == .cream ? theme.onText : checkInk)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(theme.accent, in: Capsule())
                        .opacity(addIsOff ? 0.5 : 1)
                }
                .buttonStyle(.plain).disabled(addIsOff).padding(.top, 14)
                everyRow.padding(.top, 14)
                Text("Highlighted words are always dark ink. Colours are softened on Clay and Night so they don’t glare.")
                    .font(ReaderFonts.ui(12.5)).foregroundStyle(theme.secondary).multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity).padding(.horizontal, 4).padding(.top, 10)
            }
            .padding(.horizontal, 20).padding(.top, 22).padding(.bottom, 28)
        }
        .background(theme.card.ignoresSafeArea())
        .foregroundStyle(theme.text)
        .presentationDragIndicator(.visible)
        .presentationDetents([.large])
        .presentationBackground(theme.card)
        .preferredColorScheme(theme.colorScheme)
    }

    private var header: some View {
        HStack {
            Text("Highlight colours").font(ReaderFonts.ui(24, weight: .heavy)).accessibilityAddTraits(.isHeader)
            Spacer()
            Button { if let onDone { onDone() } else { dismiss() } } label: {
                Text("Done").font(ReaderFonts.ui(15, weight: .bold)).foregroundStyle(theme.onText)
                    .padding(.horizontal, 18).frame(height: 40).background(theme.text, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var preview: some View {
        let shown = HighlightPalette.display(base: selected, theme: theme)
        return VStack(alignment: .leading, spacing: 2) {
            Text("Preview · \(HighlightPalette.name(of: selected))")
                .font(ReaderFonts.ui(12, weight: .bold)).foregroundStyle(theme.secondary)
            HangingLine(
                pieces: [PassagePiece(kind: .number, string: "3", verse: 3),
                         PassagePiece(kind: .text(italic: false),
                                      string: " And God said, Let there be light: and there was light.", verse: 3)],
                style: PassageStyle(theme: theme, size: 17, fontChoice: .serif, showNumbers: true, showItalics: false),
                highlightedVerse: nil, verse: nil, hangingIndent: 0, marks: [3: shown])
                .readerBleed()
                .accessibilityLabel("3 And God said, Let there be light: and there was light.")
        }
        .padding(.horizontal, 14).padding(.vertical, 12).frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.page, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(.top, 14)
        .accessibilityElement(children: .combine)
    }

    private func sectionTitle(_ title: String, trailing: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(ReaderFonts.ui(12, weight: .heavy)).tracking(1.4)
            Spacer()
            Text(trailing).font(ReaderFonts.ui(12))
        }
        .foregroundStyle(theme.secondary)
    }

    /// Presets (show or hide) followed by the reader's own colours (tap to preview, ✕ to delete).
    private var menuRow: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 6)
        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(HighlightPalette.presets) { preset in
                let off = hidden.contains(preset.id)
                menuCell(name: preset.name, base: preset.base, dimmed: off, mark: off ? "xmark.circle" : "checkmark",
                         label: "\(off ? "Show" : "Hide") \(preset.name)", deletable: false) {
                    var next = hidden
                    if off { next.remove(preset.id) } else { next.insert(preset.id) }
                    hiddenRaw = HighlightPalette.presets.map(\.id).filter(next.contains).joined(separator: ",")
                }
            }
            ForEach(custom, id: \.self) { base in
                menuCell(name: HighlightPalette.name(of: base), base: base, dimmed: false, mark: "checkmark",
                         label: "Preview \(HighlightPalette.name(of: base))", deletable: true) { selected = base }
            }
        }
    }

    private func menuCell(name: String, base: String, dimmed: Bool, mark: String, label: String, deletable: Bool,
                          tap: @escaping () -> Void) -> some View {
        VStack(spacing: 4) {
            Button(action: tap) {
                Circle().fill(Color(hex: HighlightPalette.display(base: base, theme: theme)))
                    .frame(width: 44, height: 44)
                    .overlay { Circle().stroke(.black.opacity(0.12), lineWidth: 1) }
                    .overlay { if !dimmed { Image(systemName: mark).font(.system(size: 14, weight: .heavy)).foregroundStyle(checkInk) } }
                    .opacity(dimmed ? 0.35 : 1)
            }
            .buttonStyle(.plain)
            .overlay(alignment: .topTrailing) {
                if deletable {
                    Button { deleteCustom(base) } label: {
                        Image(systemName: "xmark").font(.system(size: 9, weight: .heavy)).foregroundStyle(theme.card)
                            .frame(width: 22, height: 22).background(theme.text, in: Circle())
                            .overlay { Circle().stroke(theme.card, lineWidth: 2) }
                    }
                    .buttonStyle(.plain).offset(x: 6, y: -4)
                    .accessibilityLabel("Delete \(name)")
                }
            }
            .accessibilityLabel(label)
            Text(name).font(ReaderFonts.ui(11)).foregroundStyle(theme.secondary).lineLimit(1).minimumScaleFactor(0.8)
        }
    }

    private var grid: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 9)
        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(HighlightPalette.grid, id: \.hex) { entry in
                let on = entry.hex == selected
                Button { selected = entry.hex } label: {
                    Circle().fill(Color(hex: entry.hex)).frame(width: 32, height: 32)
                        .padding(on ? 2 : 0)
                        .overlay { if on { Circle().stroke(theme.text, lineWidth: 2) } }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(entry.name)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }

    private var looks: some View {
        HStack(spacing: 8) {
            ForEach(ReaderTheme.allCases) { look in
                HStack {
                    Text(look.title).font(ReaderFonts.ui(12, weight: .bold)).foregroundStyle(look.secondary)
                    Spacer(minLength: 2)
                    Text("light").font(ReaderFonts.bible(15, choice: .serif)).foregroundStyle(checkInk)
                        .padding(.horizontal, 5)
                        .background(Color(hex: HighlightPalette.display(base: selected, theme: look)), in: RoundedRectangle(cornerRadius: 4))
                }
                .padding(.horizontal, 10).padding(.vertical, 8).frame(maxWidth: .infinity)
                .background(look.page, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(look.title) preview")
            }
        }
    }

    private var everyRow: some View {
        Toggle(isOn: $everyTranslation) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Same highlights in every translation").font(ReaderFonts.ui(15, weight: .bold))
                Text(everyTranslation ? "A highlight follows the verse when you switch." : "Each translation keeps its own highlights.")
                    .font(ReaderFonts.ui(12.5)).foregroundStyle(theme.secondary)
            }
        }
        .toggleStyle(ReaderSwitchStyle())
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(theme.page, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func addSelected() {
        guard !addIsOff else { return }
        customRaw = HighlightSettings.raw(custom + [selected])
    }

    private func deleteCustom(_ base: String) {
        customRaw = HighlightSettings.raw(custom.filter { $0 != base })
    }
}

#Preview("Highlight colours · Night") {
    Color.clear.sheet(isPresented: .constant(true)) { HighlightColoursSheet(theme: .night) }
}
