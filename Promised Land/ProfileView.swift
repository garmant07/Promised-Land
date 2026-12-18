import SwiftUI
import SwiftData

/// Your character, reading at a glance, journeys and crowns.
struct ProfileView: View {
    @Environment(\.appTheme) private var theme
    /// Opens edit mode on the island (closing this sheet).
    var onEditIsland: (() -> Void)? = nil
    /// Your island, for the share image.
    var island: Island = .empty

    @CurrentAvatar private var avatar: Avatar
    @ProgressQuery private var progress: GameProgress
    @Query private var reads: [ChapterRead]
    @Environment(\.dismiss) private var dismiss
    @State private var showingSettings = false
    @State private var editingCharacter = false
    @State private var showingStats = false
    @State private var showingCrowns = false
    @State private var showingThrone = false
    @State private var openJourney: JourneyLink?
    @State private var sharing: ShareImage?
    @State private var showingBasket = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ProfileCharacterCard(avatar: avatar, readingSince: reads.filter(\.checked).map(\.date).min(),
                                         edit: { editingCharacter = true }, share: share)
                    ProfileStatsGrid(streak: progress.streak, chapters: progress.chaptersReadThisYear,
                                     fraction: progress.overallFraction, places: progress.startedCount)
                    ProfileJourneysCard(completed: Set(progress.unlockedJourneys.map(\.id))) {
                        openJourney = JourneyLink(id: $0)
                    }
                    ProfileCrownsCard(earned: progress.totalCrownsEarned,
                                      canEnterThrone: progress.hasCompletedBible,
                                      seeCrowns: { showingCrowns = true }, throneRoom: { showingThrone = true })
                    SettingsCard {
                        SettingsActionRow(spec: ProfileRows.history) { showingStats = true }
                        SettingsActionRow(spec: ProfileRows.basket) { showingBasket = true }
                        if let onEditIsland {
                            SettingsActionRow(spec: ProfileRows.editIsland, action: onEditIsland)
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .themedScreen()
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showingSettings = true } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "gearshape")
                            Text("Settings")
                        }
                    }
                        .tint(theme.accent)
                        .accessibilityLabel("Settings")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.tint(theme.accent)
                }
            }
            .sheet(isPresented: $showingSettings) { SettingsView() }
            .sheet(isPresented: $editingCharacter) { AvatarEditingFlowView { editingCharacter = false } }
            .sheet(isPresented: $showingStats) { StatsView() }
            .sheet(isPresented: $showingBasket) { BasketView() }
            .sheet(isPresented: $showingCrowns) { CrownsView() }
            .sheet(isPresented: $showingThrone) { ThroneRoomView() }
            .sheet(item: $sharing) { SharePreviewSheet(image: $0.image) }
            .sheet(item: $openJourney) { link in
                if let journey = CharacterJourneys.journey(id: link.id) {
                    NavigationStack {
                        JourneyMapView(journey: journey)
                            .readingDestinations()
                            .toolbar {
                                ToolbarItem(placement: .confirmationAction) {
                                    Button("Done") { openJourney = nil }
                                }
                            }
                    }
                }
            }
        }
    }

    private func share() {
        let image = ShareRender.card(title: avatar.name.isEmpty ? "My Promised Land" : "\(avatar.name)'s Promised Land",
                                     subtitle: "\(progress.startedCount) of 66 places begun",
                                     artwork: IslandPicture(island: island),
                                     avatar: avatar, streak: progress.streak, chaptersThisYear: progress.chaptersReadThisYear)
        if let image { sharing = ShareImage(image: image) }
    }

}

#Preview("Profile") {
    ProfileView().modelContainer(PreviewData.container)
}
