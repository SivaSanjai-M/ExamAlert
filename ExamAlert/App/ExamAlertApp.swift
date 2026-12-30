import SwiftUI
import SwiftData

@main
struct ExamAlertApp: App {
    @StateObject private var coordinator = AppCoordinator()
    @StateObject private var notificationManager = NotificationManager.shared
    private let modelContainer: ModelContainer

    init() {
        let container = PersistenceController.makeContainer()
        self.modelContainer = container
        BackgroundRefreshManager.register(modelContainer: container)
    }

    var body: some Scene {
        WindowGroup {
            ContentEntryView()
                .environmentObject(coordinator)
                .environmentObject(notificationManager)
                .modelContainer(modelContainer)
                .tint(AppPalette.primary)
                .task {
                    PersistenceController.bootstrapDefaultsIfNeeded(context: modelContainer.mainContext)
                    notificationManager.configure()
                    BackgroundRefreshManager.scheduleNextRefresh()
                }
                .onChange(of: notificationManager.pendingOpenOpportunityID) { _, newValue in
                    guard let id = newValue else { return }
                    coordinator.openOpportunityFromNotification(id: id)
                    notificationManager.pendingOpenOpportunityID = nil
                }
        }
    }
}

private struct ContentEntryView: View {
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var coordinator: AppCoordinator

    var body: some View {
        Group {
            if let profile = profiles.first, profile.hasCompletedOnboarding {
                RootTabView(profile: profile)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                OnboardingFlowView(existingProfile: profiles.first) {
                    withAnimation(AppAnimation.gentle) {
                        coordinator.selectedTab = .home
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(AppAnimation.gentle, value: profiles.first?.hasCompletedOnboarding ?? false)
        .task {
            // Best-effort foreground refresh if user has already completed onboarding
            if let profile = profiles.first, profile.hasCompletedOnboarding {
                await coordinator.performForegroundRefresh(context: modelContext, profile: profile)
            }
        }
    }
}
