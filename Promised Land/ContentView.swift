import SwiftUI
import SwiftData

enum ContentViewRouting {
    static func shouldPresentAvatarUpdate(
        hasOnboarded: Bool,
        sex: AvatarSex?,
        finishedOnboardingThisSession: Bool
    ) -> Bool {
        !finishedOnboardingThisSession
            && AvatarUpdateRouting.shouldPresent(hasOnboarded: hasOnboarded, sex: sex)
    }
}

struct ContentView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.modelContext) private var context
    @AppStorage(StorageKeys.hasOnboarded) private var hasOnboarded = false
    @Query private var profiles: [AvatarProfile]
    @State private var showingAvatarUpdate = false
    @State private var gate = PresentationGate()
    @State private var finishedOnboardingThisSession = false
    @State private var windowSize = CGSize.zero

    var body: some View {
        HomeView()
            .tint(theme.accent)
            .environment(\.presentationGate, gate)
        .onGeometryChange(for: CGSize.self) { $0.size } action: { size in
            // Reject bad values and tiny changes so the layout never loops.
            guard size.width.isFinite, size.height.isFinite, size.width > 0, size.height > 0,
                  abs(size.width - windowSize.width) > 0.5 || abs(size.height - windowSize.height) > 0.5 else { return }
            windowSize = size
        }
        .fullScreenCover(isPresented: Binding(get: { !hasOnboarded }, set: { hasOnboarded = !$0 }), onDismiss: {
            decideWhetherToShowAvatarUpdate()
        }) {
            OnboardingView {
                try? context.save()
                finishedOnboardingThisSession = true
                FirstJourneyStore.finishOnboarding()
                hasOnboarded = true
            }
        }
        .fullScreenCover(isPresented: $showingAvatarUpdate) {
            AvatarEditingFlowView { showingAvatarUpdate = false }
        }
        .onAppear {
            _ = FirstJourneyStore.bootstrap(hasOnboarded: hasOnboarded)
            decideWhetherToShowAvatarUpdate()
        }
        .onChange(of: hasOnboarded) { _, _ in decideWhetherToShowAvatarUpdate() }
        // The avatar update waits for a reveal, then shows once it has finished or been skipped.
        .onChange(of: gate.revealHolding) { _, _ in decideWhetherToShowAvatarUpdate() }
        .onChange(of: showingAvatarUpdate) { _, showing in gate.avatarUpdateShowing = showing }
        .onChange(of: profiles.first?.config.sex) { _, _ in decideWhetherToShowAvatarUpdate() }
        .task {
            AvatarProfile.ensure(in: context)
            IslandMigration.run(context)
            // First run with an API key: find the translations' Bible ids (one request, saved).
            await BibleServices.shared.prepare()
            decideWhetherToShowAvatarUpdate()
        }
        // Outermost, so every sheet, cover and popover below it sees the window's size.
        .environment(\.windowSize, windowSize)
    }

    private func decideWhetherToShowAvatarUpdate() {
        guard !showingAvatarUpdate else { return }
        guard AvatarUpdateRouting.shouldPresent(hasOnboarded: hasOnboarded, sex: profiles.first?.config.sex,
                                                gate: gate) else { return }
        guard !finishedOnboardingThisSession else { return }
        showingAvatarUpdate = true
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container)
}
