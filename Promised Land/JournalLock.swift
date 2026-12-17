import SwiftUI
import UIKit
import LocalAuthentication

/// Asks the device who is there. The real one uses Face ID with the passcode as the fallback;
/// tests use a mock and never touch biometrics.
@MainActor
protocol JournalAuthenticating {
    /// False when the device has no passcode (so neither Face ID nor a passcode can be asked for).
    var isAvailable: Bool { get }
    func authenticate(reason: String) async -> Bool
}

struct DeviceJournalAuthenticator: JournalAuthenticating {
    var isAvailable: Bool {
        var error: NSError?
        return LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }

    func authenticate(reason: String) async -> Bool {
        let context = LAContext()
        do { return try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) }
        catch { return false }
    }
}

/// One lock for the whole journal: home, editor, paged reader and the reader's notes sheet.
/// Reading, quizzes and the island never look at it.
@MainActor @Observable
final class JournalLockState {
    static let enabledKey = "journal.lockEnabled"
    static let shared = JournalLockState()

    private let defaults: UserDefaults
    var authenticator: JournalAuthenticating
    /// The Face ID lock setting. Off by default.
    private(set) var isEnabled: Bool
    /// True once the person has proved who they are since the app last went to the background.
    private(set) var isUnlocked = false
    private(set) var isAuthenticating = false

    init(defaults: UserDefaults = AppPreferences.defaults,
         authenticator: JournalAuthenticating? = nil) {
        self.defaults = defaults
        self.authenticator = authenticator ?? DeviceJournalAuthenticator()
        isEnabled = defaults.bool(forKey: Self.enabledKey)
    }

    var isLocked: Bool { isEnabled && !isUnlocked }
    var isAvailable: Bool { authenticator.isAvailable }

    /// Every time the app goes to the background the journal locks again.
    func lockForBackground() { isUnlocked = false }

    @discardableResult
    func unlock() async -> Bool {
        guard isLocked, !isAuthenticating else { return !isLocked }
        isAuthenticating = true
        defer { isAuthenticating = false }
        let ok = await authenticator.authenticate(reason: "Unlock your journal.")
        if ok { isUnlocked = true }
        return ok
    }

    /// Turning the lock on or off asks first, so someone else holding an open phone can't change it.
    /// Returns whether the setting now has the requested value.
    @discardableResult
    func setEnabled(_ wanted: Bool) async -> Bool {
        guard wanted != isEnabled else { return true }
        if wanted && !authenticator.isAvailable { return false }
        guard !isAuthenticating else { return false }
        isAuthenticating = true
        defer { isAuthenticating = false }
        let reason = wanted ? "Turn on the journal lock." : "Turn off the journal lock."
        guard await authenticator.authenticate(reason: reason) else { return false }
        isEnabled = wanted
        defaults.set(wanted, forKey: Self.enabledKey)
        // They just proved who they are, so don't ask again straight away.
        isUnlocked = wanted
        return true
    }
}

/// Shows its content, or the lock screen while the journal is locked. The content stays in place
/// (hidden and untouchable) so an open editor keeps its draft.
struct JournalLockGate<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    var lock: JournalLockState = .shared
    @ViewBuilder let content: () -> Content

    var body: some View {
        // Covered while locked, and also whenever the app isn't active (app switcher, Control Centre, the Face ID
        // sheet), so a snapshot of the app never shows entries. Face ID is only asked for after the background.
        let covered = lock.isEnabled && (lock.isLocked || scenePhase != .active)
        ZStack {
            content()
                .opacity(covered ? 0 : 1)
                .allowsHitTesting(!covered)
                .accessibilityHidden(covered)
            if covered {
                // No fade: the cover must be there before the system takes its snapshot.
                JournalLockScreen(lock: lock, back: { dismiss() })
            }
        }
        .onChange(of: covered) { _, nowCovered in
            if nowCovered {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
        }
    }
}

/// `JournalLock` mockup.
struct JournalLockScreen: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.scenePhase) private var scenePhase
    let lock: JournalLockState
    let back: () -> Void
    @State private var asked = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: back) {
                    Image(systemName: "chevron.left").font(.body.bold())
                        .frame(width: 44, height: 44).background(theme.chip, in: Circle())
                }
                .accessibilityLabel("Back")
                Spacer()
            }
            .padding(.horizontal, 16).padding(.top, 8)
            Spacer()
            VStack(spacing: 14) {
                Image(systemName: "lock").font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(theme.accent)
                    .frame(width: 84, height: 84).background(theme.chip, in: Circle())
                Text("Your journal is locked").font(ReaderFonts.ui(26, weight: .heavy))
                    .multilineTextAlignment(.center)
                Text("Only you can open it. Your reading and your island aren't affected.")
                    .font(ReaderFonts.ui(16)).foregroundStyle(theme.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 36)
            Button { Task { await lock.unlock() } } label: {
                Label("Unlock with Face ID", systemImage: "faceid")
                    .font(ReaderFonts.ui(17, weight: .heavy))
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(theme.text, in: Capsule()).foregroundStyle(theme.onText)
            }
            .padding(.horizontal, 32).padding(.top, 28)
            .accessibilityIdentifier("journal-unlock")
            // The system sheet offers the passcode as soon as Face ID fails or is cancelled.
            Button("Use passcode") { Task { await lock.unlock() } }
                .font(ReaderFonts.ui(16, weight: .heavy)).foregroundStyle(theme.accent)
                .frame(minHeight: 44).padding(.top, 8)
                .accessibilityIdentifier("journal-use-passcode")
            Spacer()
            Spacer()
        }
        .foregroundStyle(theme.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(theme.page.ignoresSafeArea())
        .accessibilityIdentifier("journal-lock-screen")
        .onAppear { askOnce() }
        .onChange(of: scenePhase) { _, phase in
            // Ask again only after the app really went to the background. The system's own Face ID sheet makes the
            // scene inactive and active again; asking then would bring the sheet straight back after Cancel.
            if phase == .background { asked = false }
            if phase == .active { askOnce() }
        }
    }

    private func askOnce() {
        guard !asked, scenePhase == .active, !ProcessInfo.processInfo.arguments.contains("-uiTestStore") else { return }
        asked = true
        Task { await lock.unlock() }
    }
}

#Preview("Journal locked") {
    let lock = JournalLockState(defaults: UserDefaults(suiteName: "preview.lock") ?? .standard)
    JournalLockScreen(lock: lock, back: {})
}
