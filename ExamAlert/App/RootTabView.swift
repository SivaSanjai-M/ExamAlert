import SwiftUI
import SwiftData

struct RootTabView: View {
    let profile: UserProfile
    @EnvironmentObject private var coordinator: AppCoordinator
    @Query private var allOpportunities: [Opportunity]

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            DashboardView(profile: profile)
                .tabItem {
                    Label(AppTab.home.title, systemImage: AppTab.home.systemImage)
                }
                .tag(AppTab.home)

            ExploreView(profile: profile)
                .tabItem {
                    Label(AppTab.explore.title, systemImage: AppTab.explore.systemImage)
                }
                .tag(AppTab.explore)

            ApplicationsView(profile: profile)
                .tabItem {
                    Label(AppTab.applications.title, systemImage: AppTab.applications.systemImage)
                }
                .tag(AppTab.applications)

            CalendarView(profile: profile)
                .tabItem {
                    Label(AppTab.calendar.title, systemImage: AppTab.calendar.systemImage)
                }
                .tag(AppTab.calendar)

            ProfileView(profile: profile)
                .tabItem {
                    Label(AppTab.profile.title, systemImage: AppTab.profile.systemImage)
                }
                .tag(AppTab.profile)
        }
        .sheet(isPresented: Binding(
            get: { coordinator.deepLinkedOpportunityID != nil },
            set: { if !$0 { coordinator.deepLinkedOpportunityID = nil } }
        )) {
            if let id = coordinator.deepLinkedOpportunityID,
               let opportunity = allOpportunities.first(where: { $0.id == id }) {
                NavigationStack {
                    OpportunityDetailView(opportunity: opportunity, profile: profile)
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                Button("Close") {
                                    coordinator.deepLinkedOpportunityID = nil
                                }
                            }
                        }
                }
            } else {
                ExamAlertEmptyState(
                    systemImage: "bell.slash",
                    title: "Opportunity Not Found",
                    message: "This opportunity may have been removed from your local storage."
                )
            }
        }
    }
}
