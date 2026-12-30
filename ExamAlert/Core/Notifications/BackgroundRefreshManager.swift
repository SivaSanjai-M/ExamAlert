import Foundation
import BackgroundTasks
import SwiftData

/// Best-effort background refresh using Apple's BackgroundTasks framework.
/// iOS schedules tasks opportunistically and does not guarantee continuous background execution.
@MainActor
enum BackgroundRefreshManager {
    static let refreshTaskIdentifier = "com.examalert.app.refresh"

    static func register(modelContainer: ModelContainer) {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: refreshTaskIdentifier, using: nil) { task in
            guard let appRefreshTask = task as? BGAppRefreshTask else {
                task.setTaskCompleted(success: false)
                return
            }
            nonisolated(unsafe) let taskBox = appRefreshTask
            let containerBox = modelContainer

            let refreshWork = Task { @MainActor in
                scheduleNextRefresh()
                let context = ModelContext(containerBox)
                let profile = try? context.fetch(FetchDescriptor<UserProfile>()).first
                let service = OpportunityDiscoveryService()
                let summary = await service.syncAll(context: context, profile: profile)
                taskBox.setTaskCompleted(success: summary.failedCount == 0)
            }
            taskBox.expirationHandler = {
                refreshWork.cancel()
            }
        }
    }

    static func scheduleNextRefresh() {
        let request = BGAppRefreshTaskRequest(identifier: refreshTaskIdentifier)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 6 * 60 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }
}
