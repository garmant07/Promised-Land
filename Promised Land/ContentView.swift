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
    @Environment(\.modelContext) private var context
    @AppStorage(StorageKeys.hasOnboarded) private var hasOnboarded = false
    @Query private var profiles: [AvatarProfile]
    @State private var showingAvatarUpdate = false
    @State private var gate = PresentationGate()
    @State private var finishedOnboardingThisSession = false

    var body: some View {
        HomeView()
            .tint(Color.primaryBrown)
            .environment(\.presentationGate, gate)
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
