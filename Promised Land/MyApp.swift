import SwiftUI
import SwiftData
import UIKit
import TipKit

@main struct MyApp: App {
    /// The store opens through the migration plan (AppSchema.swift), so saved progress always carries over.
    private let container: ModelContainer = {
        do {
            DailyReadRule.start()
            let container = try AppSchema.container()
            #if DEBUG
            DebugSeed.apply(to: container.mainContext)
            #endif
            // Synchronous: no scene or journal UI exists until every entry is filed.
            try JournalStore.backfill(in: container.mainContext)
            IslandBackfill.run(container.mainContext)
            return container
        } catch {
            fatalError("Could not open the saved progress: \(error)")
        }
    }()

    #if DEBUG
    @AppStorage("debug.fpsOverlay") private var showsFPS = false
    #endif

    init() {
        AppThemeChoice.initializeDefault()
        #if DEBUG
        // "-resetTips" shows every tip again (before TipKit starts).
        if ProcessInfo.processInfo.arguments.contains("-resetTips") { try? Tips.resetDatastore() }
        #endif
        try? Tips.configure([.displayFrequency(.immediate)])
        // Migrate before ContentView and any @AppStorage-backed setting can be read.
        ReadingStrictMode.migrate()
        let navigationAppearance = UINavigationBarAppearance()
        navigationAppearance.titleTextAttributes = [.foregroundColor: UIColor.label]
        navigationAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.label]

        let navigationBar = UINavigationBar.appearance()
        navigationBar.standardAppearance = navigationAppearance
        navigationBar.scrollEdgeAppearance = navigationAppearance
        navigationBar.compactAppearance = navigationAppearance
        navigationBar.tintColor = UIColor.label

        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-exportSprites") {
            SpriteBaseExporter.export()
        }
        // "-perfLog" prints frame rate and the island's main-thread time once a second.
        PerfProbe.setEnabled(UserDefaults.standard.bool(forKey: "debug.fpsOverlay"))
        #endif
    }

    var body: some Scene {
        WindowGroup {
            AppThemeRoot()
                #if DEBUG
                .onChange(of: showsFPS) { _, enabled in PerfProbe.setEnabled(enabled) }
                #endif
        }
        .modelContainer(container)
    }
}

/// Each window resolves from its own screen, above the scene's forced status-bar appearance.
private struct AppThemeRoot: View {
    @AppStorage(ReaderSettings.theme) private var themeRaw = AppThemeChoice.system.rawValue
    @State private var systemStyle: UIUserInterfaceStyle = .unspecified

    var body: some View {
        let theme = (AppThemeChoice(rawValue: themeRaw) ?? .system).resolved(for: systemStyle)
        ZStack {
            Color.clear
            if systemStyle != .unspecified {
                ContentView()
            }
        }
        .modifier(ReaderAppearanceScheme())
        .environment(\.appTheme, theme)
        .background {
            SystemAppearanceReader(followsSystem: themeRaw == AppThemeChoice.system.rawValue) { systemStyle = $0 }
                .frame(width: 0, height: 0)
                .accessibilityHidden(true)
        }
    }
}

private struct SystemAppearanceReader: UIViewRepresentable {
    var followsSystem: Bool
    var changed: (UIUserInterfaceStyle) -> Void

    func makeUIView(context: Context) -> AppearanceView {
        let view = AppearanceView()
        view.changed = changed
        view.followsSystem = followsSystem
        return view
    }

    func updateUIView(_ view: AppearanceView, context: Context) {
        view.changed = changed
        view.followsSystem = followsSystem
        view.refresh()
    }

    final class AppearanceView: UIView {
        var changed: ((UIUserInterfaceStyle) -> Void)?
        var followsSystem = false {
            didSet { if oldValue != followsSystem { updateObservation() } }
        }
        private var lastStyle: UIUserInterfaceStyle = .unspecified
        private var observation: Task<Void, Never>?

        override init(frame: CGRect) {
            super.init(frame: frame)
            NotificationCenter.default.addObserver(self, selector: #selector(sceneActivated),
                                                   name: UIScene.didActivateNotification, object: nil)
            NotificationCenter.default.addObserver(self, selector: #selector(sceneDeactivated),
                                                   name: UIScene.willDeactivateNotification, object: nil)
        }

        required init?(coder: NSCoder) { nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            refresh()
            updateObservation()
        }

        @objc private func sceneActivated(_ notification: Notification) {
            guard notification.object as? UIWindowScene === window?.windowScene else { return }
            refresh()
            updateObservation()
        }

        @objc private func sceneDeactivated(_ notification: Notification) {
            guard notification.object as? UIWindowScene === window?.windowScene else { return }
            observation?.cancel()
            observation = nil
        }

        func refresh() {
            // preferredColorScheme overrides BOTH the scene and window traits. Only the screen
            // still reports the system's appearance. Never use UIScreen.main: windows can move.
            guard let screen = window?.windowScene?.screen else { return }
            let style = screen.traitCollection.userInterfaceStyle
            guard style != .unspecified, style != lastStyle else { return }
            lastStyle = style
            // Attachment can happen inside a SwiftUI update; publish after that transaction.
            Task { @MainActor [weak self] in self?.changed?(style) }
        }

        private func updateObservation() {
            observation?.cancel()
            observation = nil
            guard followsSystem, window?.windowScene?.activationState == .foregroundActive else { return }
            // UIScreen has no public appearance-change registration. Check once per second only
            // while Match iPhone is active in a foreground window, including scheduled changes
            // that happen without leaving the app. Scene activation above refreshes immediately.
            observation = Task { @MainActor [weak self] in
                while !Task.isCancelled {
                    guard self != nil else { return }
                    self?.refresh()
                    do { try await Task.sleep(for: .seconds(1)) }
                    catch { return }
                }
            }
        }
    }
}
