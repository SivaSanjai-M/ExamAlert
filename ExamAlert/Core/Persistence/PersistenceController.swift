import Foundation
import SwiftData

@MainActor
enum PersistenceController {
    static let schema = Schema([
        UserProfile.self,
        EducationRecord.self,
        Skill.self,
        Interest.self,
        Opportunity.self,
        OpportunitySource.self,
        EligibilityAssessment.self,
        ApplicationRecord.self,
        RecruitmentEvent.self,
        NotificationPreference.self,
        SavedOpportunity.self
    ])

    static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory,
            allowsSave: true
        )
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ExamAlert SwiftData ModelContainer: \(error.localizedDescription)")
        }
    }

    /// Seeds ONLY verified official portal directory entries and default reminder preferences.
    /// Does NOT seed any fake recruitment vacancies or mock statistics.
    static func bootstrapDefaultsIfNeeded(context: ModelContext) {
        seedOfficialSources(context: context)
        seedNotificationPreferences(context: context)
        try? context.save()
    }

    private static func seedOfficialSources(context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<OpportunitySource>())) ?? []
        let existingKeys = Set(existing.map(\.providerKey))

        for descriptor in OfficialSourceRegistry.verifiedAuthorities where !existingKeys.contains(descriptor.providerKey) {
            let source = OpportunitySource(
                providerKey: descriptor.providerKey,
                name: descriptor.name,
                shortName: descriptor.shortName,
                category: descriptor.category,
                sector: descriptor.sector,
                officialPortalURL: descriptor.officialPortalURL,
                feedURL: descriptor.feedURL,
                feedSupport: descriptor.feedSupport,
                sourceDescription: descriptor.description,
                isOfficial: descriptor.isOfficial
            )
            context.insert(source)
        }
    }

    private static func seedNotificationPreferences(context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<NotificationPreference>())) ?? []
        let existingTypes = Set(existing.map(\.typeRaw))

        for reminderType in ReminderType.allCases where !existingTypes.contains(reminderType.rawValue) {
            context.insert(NotificationPreference(type: reminderType, isEnabled: true))
        }
    }

    /// Re-evaluates all stored opportunities against the latest saved UserProfile snapshot.
    static func recalculateAllEligibility(context: ModelContext, profile: UserProfile) {
        let snapshot = profile.makeSnapshot()
        let opportunities = (try? context.fetch(FetchDescriptor<Opportunity>())) ?? []

        for opportunity in opportunities {
            let result = EligibilityEngine.evaluate(
                profile: snapshot,
                opportunity: opportunity.makeSnapshot()
            )
            if let existing = opportunity.latestAssessment {
                existing.status = result.status
                existing.summary = result.summary
                existing.reasons = result.reasons
                existing.caveats = result.caveats
                existing.manualVerificationItems = result.manualVerificationItems
                existing.evaluatedProfileUpdatedAt = profile.updatedAt
                existing.evaluatedAt = Date()
            } else {
                let assessment = EligibilityAssessment(
                    status: result.status,
                    summary: result.summary,
                    reasons: result.reasons,
                    caveats: result.caveats,
                    manualVerificationItems: result.manualVerificationItems,
                    evaluatedProfileUpdatedAt: profile.updatedAt,
                    evaluatedAt: Date()
                )
                assessment.opportunity = opportunity
                context.insert(assessment)
            }
        }
        try? context.save()
    }

    /// Completely wipes local user data (for Settings > Delete All My Data).
    static func deleteAllUserData(context: ModelContext) throws {
        try context.delete(model: UserProfile.self)
        try context.delete(model: EducationRecord.self)
        try context.delete(model: Skill.self)
        try context.delete(model: Interest.self)
        try context.delete(model: EligibilityAssessment.self)
        try context.delete(model: ApplicationRecord.self)
        try context.delete(model: SavedOpportunity.self)
        try context.delete(model: RecruitmentEvent.self)
        try context.delete(model: Opportunity.self)
        try context.save()
        bootstrapDefaultsIfNeeded(context: context)
    }
}
