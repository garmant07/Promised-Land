import SwiftUI

nonisolated struct WidgetPalette {
    let card, text, secondary, accent, line: String

    static func resolve(_ raw: String, dark: Bool) -> Self {
        switch raw == "system" ? (dark ? "night" : "cream") : raw {
        case "clay":
            Self(card: "7E4D3E", text: "FBEFE2", secondary: "FBEFE2", accent: "FFDDC9", line: "A87563")
        case "night":
            Self(card: "2E2118", text: "F1E3CC", secondary: "BFA88E", accent: "EBA07D", line: "4A3628")
        default:
            Self(card: "FFF9EE", text: "3B2417", secondary: "7A5A45", accent: "A84A28", line: "E6D7BB")
        }
    }

    func color(_ key: KeyPath<Self, String>) -> Color {
        let rgb = UInt32(self[keyPath: key], radix: 16) ?? 0
        return Color(.sRGB, red: Double(rgb >> 16) / 255,
                     green: Double((rgb >> 8) & 255) / 255, blue: Double(rgb & 255) / 255)
    }
}
