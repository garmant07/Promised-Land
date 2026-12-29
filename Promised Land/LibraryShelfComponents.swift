import SwiftUI

/// The warm background shared by the Library hub and its journal shelves.

/// A wooden shelf board shared by Library pages.
struct LibraryPlank: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(LinearGradient(colors: [Color(hex: "#CFA474"), Color(hex: "#B98A5C")],
                                 startPoint: .top, endPoint: .bottom))
            .frame(height: 12)
            .shadow(color: Color.primaryBrown.opacity(0.22), radius: 3, y: 3)
    }
}

/// A consistent serif label above a Library shelf.
