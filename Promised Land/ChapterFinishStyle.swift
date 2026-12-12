import SwiftUI

extension ReaderTheme {
    var finishPageHex: String { switch self { case .cream: "5A3524"; case .clay: "6E3F31"; case .night: "2A1D15" } }
    var finishChipHex: String { switch self { case .cream: "43271A"; case .clay: "5E3628"; case .night: "3A2A1F" } }
    var finishInkHex: String { self == .night ? "F1E3CC" : "FBEFE2" }
    var endCardHex: String { self == .cream ? "3B2417" : finishInkHex }
    var endInkHex: String { self == .cream ? "F7EEDD" : "3B2417" }
    var rightFillHex: String { self == .night ? "2F3A22" : "EEF2DC" }
    var rightInkHex: String { self == .night ? "CFE0A8" : "2E4A1E" }
    var wrongFillHex: String { self == .night ? "3E2218" : "FBE8DF" }
    var wrongInkHex: String { self == .night ? "F2B79C" : "7A2E14" }

    var finishPage: Color { Color(hex: finishPageHex) }
    var finishChip: Color { Color(hex: finishChipHex) }
    var finishInk: Color { Color(hex: finishInkHex) }
}

struct FinishActionStyle: ButtonStyle {
    let theme: ReaderTheme
    var outlined = false
    var onBrown = false

    func makeBody(configuration: Configuration) -> some View {
        let ink = onBrown ? theme.finishInk : theme.text
        let fill = onBrown ? Color(hex: theme.finishInkHex) : theme.text
        configuration.label
            .font(ReaderFonts.ui(17, weight: .semibold))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 58)
            .foregroundStyle(outlined ? ink : (onBrown ? Color(hex: "3B2417") : theme.onText))
            .background(outlined ? Color.clear : fill, in: Capsule())
            .overlay { Capsule().stroke(outlined ? ink.opacity(onBrown ? 0.5 : 1) : .clear, lineWidth: 1) }
            .opacity(configuration.isPressed ? 0.75 : 1)
            .hoverEffect(.highlight)
    }
}

struct FinishQuestionHeader: View {
    let theme: ReaderTheme
    let questionNumber: Int
    let questionCount: Int
    let showsSkip: Bool
    let onClose: () -> Void
    let onSkip: () -> Void

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark").font(.system(size: 18, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .background(theme.finishChip, in: Circle())
            }
            .accessibilityLabel("Back to reading")
            Spacer()
            if questionCount > 0 {
                HStack(spacing: 6) {
                    ForEach(0..<questionCount, id: \.self) { number in
                        Capsule().fill(number <= questionNumber ? Color(hex: "F2AE4E") : Color(hex: "7A4F3B"))
                            .frame(width: 28, height: 8)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Question \(questionNumber + 1) of \(questionCount)")
            }
            Spacer()
            if showsSkip {
                Button("Skip", action: onSkip)
                    .font(ReaderFonts.ui(15, weight: .semibold))
                    .padding(.horizontal, 16).frame(height: 44)
                    .background(theme.finishChip, in: Capsule())
                    .accessibilityLabel("Skip questions")
            } else {
                Color.clear.frame(width: 64, height: 44)
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(theme.finishInk)
        .padding(.horizontal, 20)
        .padding(.top, 4)
    }
}

/// The small island vignette from Reflection / ReflectWrite, shared by all books.
struct FinishIslandPicture: View {
    let theme: ReaderTheme

    var body: some View {
        Canvas { context, size in
            let scale = size.width / 390
            context.scaleBy(x: scale, y: scale)
            context.fill(Path(ellipseIn: CGRect(x: 75, y: 96, width: 240, height: 44)), with: .color(theme.finishChip))
            var hill = Path()
            hill.move(to: CGPoint(x: 120, y: 112))
            hill.addCurve(to: CGPoint(x: 270, y: 112), control1: CGPoint(x: 140, y: 86), control2: CGPoint(x: 250, y: 86))
            hill.closeSubpath()
            context.fill(hill, with: .color(Color(hex: "8FA866")))
            context.fill(Path(roundedRect: CGRect(x: 176, y: 58, width: 38, height: 44), cornerRadius: 4), with: .color(Color(hex: "F1DCC6")))
            var roof = Path()
            roof.move(to: CGPoint(x: 168, y: 62)); roof.addLine(to: CGPoint(x: 195, y: 38))
            roof.addLine(to: CGPoint(x: 222, y: 62)); roof.closeSubpath()
            context.fill(roof, with: .color(Color(hex: "B58FD0")))
            context.fill(Path(roundedRect: CGRect(x: 190, y: 80, width: 10, height: 22), cornerRadius: 2), with: .color(Color(hex: "8A5A3B")))
            context.fill(Path(roundedRect: CGRect(x: 238, y: 84, width: 7, height: 26), cornerRadius: 2), with: .color(Color(hex: "7A4E32")))
            context.fill(Path(ellipseIn: CGRect(x: 227, y: 64, width: 28, height: 28)), with: .color(Color(hex: "7FA55A")))
            var sprout = Path()
            sprout.move(to: CGPoint(x: 150, y: 100)); sprout.addLine(to: CGPoint(x: 150, y: 88))
            sprout.move(to: CGPoint(x: 150, y: 92)); sprout.addQuadCurve(to: CGPoint(x: 138, y: 90), control: CGPoint(x: 142, y: 86))
            sprout.move(to: CGPoint(x: 150, y: 90)); sprout.addQuadCurve(to: CGPoint(x: 162, y: 87), control: CGPoint(x: 158, y: 82))
            context.stroke(sprout, with: .color(Color(hex: "CFDCA4")), style: StrokeStyle(lineWidth: 3, lineCap: .round))
        }
        .frame(height: 150)
        .accessibilityHidden(true)
    }
}

#Preview("Finish island") {
    FinishIslandPicture(theme: .clay).background(ReaderTheme.clay.finishPage)
}
