import SwiftUI
import SwiftData
import UIKit

@main struct MyApp: App {
    /// The store opens through the migration plan (AppSchema.swift), so saved progress always carries over.
    private let container: ModelContainer = {
        do {
            DailyReadRule.start()
            #if DEBUG
            if Stage30Preview.enabled { return try Stage30Preview.container() }
            #endif
            let container = try AppSchema.container()
            #if DEBUG
            DebugSeed.apply(to: container.mainContext)
            #endif
            // Synchronous: no scene or journal UI exists until every entry is filed.
            try JournalStore.backfill(in: container.mainContext)
            return container
        } catch {
            fatalError("Could not open the saved progress: \(error)")
        }
    }()

    #if DEBUG
    @AppStorage("debug.fpsOverlay") private var showsFPS = false
    #endif

    init() {
        // Migrate before ContentView and any @AppStorage-backed setting can be read.
        ReadingStrictMode.migrate()
        let navigationAppearance = UINavigationBarAppearance()
        navigationAppearance.titleTextAttributes = [.foregroundColor: UIColor(Color.bodyText)]
        navigationAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor(Color.bodyText)]

        let navigationBar = UINavigationBar.appearance()
        navigationBar.standardAppearance = navigationAppearance
        navigationBar.scrollEdgeAppearance = navigationAppearance
        navigationBar.compactAppearance = navigationAppearance
        navigationBar.tintColor = UIColor(Color.primaryBrown)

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
            Group {
                #if DEBUG
                if Stage30Preview.enabled { Stage30PreviewView() } else { ContentView() }
                #else
                ContentView()
                #endif
            }
                // Cream app; the Bible reader switches to light status bar text on Clay and Night
                // while it is open (see `ReaderAppearance`).
                .modifier(ReaderAppearanceScheme())
                #if DEBUG
                .onChange(of: showsFPS) { _, enabled in PerfProbe.setEnabled(enabled) }
                #endif
        }
        .modelContainer(container)
    }
}
