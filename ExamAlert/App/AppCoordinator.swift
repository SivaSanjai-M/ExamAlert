import SwiftUI
import SwiftData

enum AppTab: String, CaseIterable, Identifiable {
    case home
    case explore
    case applications
    case calendar
    case profile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Home"
        case .explore: "Explore"
        case .applications: "Applications"
        case .calendar: "Calendar"
        case .profile: "Profile"
        }
    }

    var systemImage: String {
        switch self {
        case .home: "house.fill"
        case .explore: "safari.fill"
        case .applications: "checklist"
        case .calendar: "calendar"
        case .profile: "person.crop.circle.fill"
        }
    }
}

@MainActor
final class AppCoordinator: ObservableObject {
    @Published var selectedTab: AppTab = .home
    @Published var deepLinkedOpportunityID: UUID?
    @Published var isSyncing = false
    @Published var lastSyncSummary: SyncSummary?
    @Published var exploreCategoryFilter: OpportunityCategory?

    private let discoveryService = OpportunityDiscoveryService()

    func openOpportunityFromNotification(id: UUID) {
        selectedTab = .explore
        deepLinkedOpportunityID = id
    }

    func openExplore(category: OpportunityCategory? = nil) {
        exploreCategoryFilter = category
        selectedTab = .explore
    }

    func performForegroundRefresh(context: ModelContext, profile: UserProfile?) async {
        guard !isSyncing else { return }
        isSyncing = true
        let summary = await discoveryService.syncAll(context: context, profile: profile)
        lastSyncSummary = summary
        isSyncing = false
    }
}
