import SwiftUI
import SwiftData
import UIKit
import TipKit

@main struct MyApp: App {
    static private(set) var storeURL: URL?

    /// The store opens through the migration plan (AppSchema.swift), so saved progress always carries over.
    private let container: ModelContainer = {
        do {
            DailyReadRule.start()
            let container: ModelContainer
            #if DEBUG
            if AppPreferences.isUITest {
                container = try ModelContainer(for: Schema(AppSchema.models), configurations:
                    ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none))
            } else {
                container = try AppSchema.container()
            }
            #else
            container = try AppSchema.container()
            #endif
            #if DEBUG
            DebugSeed.apply(to: container.mainContext)
            try JournalEditorFixtures.prepare(in: container.mainContext)
            #endif
            // Synchronous: no scene or journal UI exists until every entry is filed.
            try JournalStore.backfill(in: container.mainContext)
            IslandBackfill.run(container.mainContext)
            MyApp.storeURL = container.configurations.first?.url
            return container
        } catch {
            fatalError("Could not open the saved progress: \(error)")
        }
    }()

    #if DEBUG
    @AppStorage("debug.fpsOverlay", store: AppPreferences.defaults) private var showsFPS = false
    #endif

    init() {
        AppThemeChoice.initializeDefault()
        #if DEBUG
        // "-resetTips" shows every tip again (before TipKit starts).
        if ProcessInfo.processInfo.arguments.contains("-resetTips") {
            #if targetEnvironment(simulator)
            if !AppPreferences.isUITest { try? Tips.resetDatastore() }
            #else
            NSLog("WARNING: -resetTips ignored on a real device; saved data is protected.")
            #endif
        }
        #endif
        #if DEBUG
        if AppPreferences.isUITest {
            let location = FileManager.default.temporaryDirectory.appendingPathComponent("UITestTips-\(UUID().uuidString)")
            do {
                try FileManager.default.createDirectory(at: location, withIntermediateDirectories: true)
                try Tips.configure([.displayFrequency(.immediate), .datastoreLocation(.url(location))])
            } catch {
                fatalError("Cannot configure isolated UI test tips: \(error)")
            }
        } else {
            try? Tips.configure([.displayFrequency(.immediate)])
        }
        #else
        try? Tips.configure([.displayFrequency(.immediate)])
        #endif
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
        PerfProbe.setEnabled(AppPreferences.defaults.bool(forKey: "debug.fpsOverlay"))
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
        .defaultAppStorage(AppPreferences.defaults)
    }
}

/// Each window resolves from its own screen, above the scene's forced status-bar appearance.
private struct AppThemeRoot: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var phase
    @AppStorage(StorageKeys.bibleTranslation) private var translation = BibleTranslation.asv.rawValue
    @AppStorage(ReaderSettings.theme) private var themeRaw = AppThemeChoice.system.rawValue
    @State private var systemStyle: UIUserInterfaceStyle = .unspecified

    var body: some View {
        let theme = (AppThemeChoice(rawValue: themeRaw) ?? .system).resolved(for: systemStyle)
        ZStack {
            Color.clear
            if systemStyle != .unspecified {
                #if DEBUG
                if JournalEditorFixtures.requestedCase != nil {
                    if JournalEditorFixtures.requestedCase == "notes" {
                        JournalNotesFixtureScreen()
                    } else {
                        JournalEditorFixtureScreen()
                    }
                } else {
                    ContentView()
                }
                #else
                ContentView()
                #endif
            }
        }
        .appLinks()
        .onAppear { WidgetSnapshotWriter.shared.schedule(context) }
        .onChange(of: phase) { _, phase in
            if phase == .active || phase == .background {
                WidgetSnapshotWriter.shared.schedule(context, immediately: phase == .background)
            }
        }
        .onChange(of: themeRaw) { WidgetSnapshotWriter.shared.schedule(context) }
        .onChange(of: translation) { WidgetSnapshotWriter.shared.schedule(context) }
        .modifier(ReaderAppearanceScheme())
        .environment(\.appTheme, theme)
        // Re-locks the journal in the background, keeps Spotlight current and opens entries from it.
        .journalSpotlight()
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

/// One preferences entry point for direct access and SwiftUI storage.
/// UI automation never opens the app's persistent preferences domains.
nonisolated enum AppPreferences {
    static var isUITest: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-uiTestStore")
        #else
        false
        #endif
    }

    static let defaults: UserDefaults = {
        #if DEBUG
        if isUITest {
            let name = "PromisedLand.UITests.\(UUID().uuidString)"
            guard let defaults = UserDefaults(suiteName: name) else {
                preconditionFailure("Cannot open isolated UI test preferences")
            }
            // A fresh suite for every launch; never fall back to the real store.
            return defaults
        }
        #endif
        return UserDefaults.standard
    }()
}
