import SwiftUI
import UIKit

/// The only external link format. Invalid links leave the app where it is.
enum AppLink: Equatable {
    case read(ChapterRef)
    case continueReading
    case newJournalEntry

    var url: URL? {
        switch self {
        case .read(let ref): URL(string: "promisedland://read/\(ref.bookID)/\(ref.chapter)")
        case .continueReading: URL(string: "promisedland://continue")
        case .newJournalEntry: URL(string: "promisedland://journal/new")
        }
    }

    init?(url: URL) {
        guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
              parts.scheme?.lowercased() == "promisedland",
              parts.user == nil, parts.password == nil, parts.port == nil,
              parts.query == nil, parts.fragment == nil else { return nil }
        switch parts.host {
        case "read":
            let path = parts.path.split(separator: "/", omittingEmptySubsequences: false)
            guard path.count == 3, path[0].isEmpty,
                  let book = BibleCatalog.book(id: String(path[1])),
                  !path[2].isEmpty, path[2].allSatisfy({ $0.isASCII && $0.isNumber }),
                  let chapter = Int(path[2]), book.chapterNumbers.contains(chapter) else { return nil }
            self = .read(ChapterRef(bookID: book.id, chapter: chapter))
        case "continue" where parts.path.isEmpty:
            self = .continueReading
        case "journal" where parts.path == "/new":
            self = .newJournalEntry
        default:
            return nil
        }
    }
}

/// One router per window. The root dismisses presentations; Home opens the existing reader.
@Observable
final class AppLinkRouter {
    struct Request {
        let id = UUID()
        let link: AppLink
    }

    struct ChapterRequest {
        let id = UUID()
        let ref: ChapterRef
    }

    private(set) var request: Request?
    private(set) var chapterRequest: ChapterRequest?

    func open(_ link: AppLink) { request = Request(link: link) }

    func openChapter(_ ref: ChapterRef) { chapterRequest = ChapterRequest(ref: ref) }
}

extension EnvironmentValues {
    @Entry var appLinks: AppLinkRouter? = nil
}

private final class AppLinkWindow {
    weak var view: UIView?
}

/// Keeps dismissal in the window that received the link, including in iPad multitasking.
private struct AppLinkWindowReader: UIViewRepresentable {
    let anchor: AppLinkWindow

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        anchor.view = view
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {}
}

private struct NewJournalLink: Identifiable {
    let id = UUID()
}

private struct AppLinksModifier: ViewModifier {
    @State private var router = AppLinkRouter()
    @State private var anchor = AppLinkWindow()
    @State private var journal: NewJournalLink?
    @State private var afterJournalDismissal: AppLinkRouter.Request?
    @AppStorage(StorageKeys.hasOnboarded) private var hasOnboarded = false
    @ProgressQuery private var progress: GameProgress

    private func open(_ request: AppLinkRouter.Request) {
        guard hasOnboarded else { return }
        if journal != nil || afterJournalDismissal != nil {
            // Let SwiftUI remove this editor and save its draft before another presentation.
            afterJournalDismissal = request
            journal = nil
            return
        }
        let link: AppLink
        if request.link == .continueReading {
            guard let suggestion = ReadingSuggestion.make(from: progress) else { return }
            link = .read(suggestion.ref)
        } else {
            link = request.link
        }
        let present = {
            // A second link received during dismissal replaces the first one.
            guard router.request?.id == request.id, hasOnboarded else { return }
            switch link {
            case .read(let ref): router.openChapter(ref)
            case .newJournalEntry: journal = NewJournalLink()
            case .continueReading: break
            }
        }
        // Use the Spotlight route's dismissal order: editors save on disappearance.
        if let root = anchor.view?.window?.rootViewController, root.presentedViewController != nil {
            root.dismiss(animated: false, completion: present)
        } else {
            present()
        }
    }

    private func takeFromInbox() {
        guard let link = AppLinkInbox.shared.take(), hasOnboarded else { return }
        router.open(link)
    }

    func body(content: Content) -> some View {
        content
            .environment(\.appLinks, router)
            .background { AppLinkWindowReader(anchor: anchor).frame(width: 0, height: 0) }
            .onOpenURL { url in
                guard hasOnboarded, let link = AppLink(url: url) else { return }
                router.open(link)
            }
            .onChange(of: router.request?.id) { _, _ in
                if let request = router.request { open(request) }
            }
            // Siri and Shortcuts leave their route in the inbox; take it the same way as a link.
            .onChange(of: AppLinkInbox.shared.pending) { _, _ in takeFromInbox() }
            .onAppear { takeFromInbox() }
            .sheet(item: $journal, onDismiss: {
                guard let request = afterJournalDismissal else { return }
                afterJournalDismissal = nil
                open(request)
            }) { _ in
                // JournalEditor uses preferredNotebook and includes JournalLockGate.
                JournalEditor(entry: nil, bookID: nil)
            }
    }
}

extension View {
    func appLinks() -> some View { modifier(AppLinksModifier()) }
}
