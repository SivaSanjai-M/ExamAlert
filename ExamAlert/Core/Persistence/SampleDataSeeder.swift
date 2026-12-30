import Foundation
import SwiftData

/// Optional, clearly labeled DEMO fixtures for testing UI, matching, charts, calendar,
/// and local notifications WITHOUT inventing real government vacancies.
/// Never auto-loaded on launch — triggered only when the user taps "Load Demo Data".
@MainActor
enum SampleDataSeeder {
    static let demoKeyPrefix = "demo::"

    static func hasDemoData(context: ModelContext) -> Bool {
        let opportunities = (try? context.fetch(FetchDescriptor<Opportunity>())) ?? []
        return opportunities.contains(where: { $0.externalKey.hasPrefix(demoKeyPrefix) })
    }

    @discardableResult
    static func loadDemoData(context: ModelContext, profile: UserProfile?) -> (opportunities: Int, applications: Int, events: Int) {
        if hasDemoData(context: context) {
            return (0, 0, 0)
        }

        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        func plusDays(_ days: Int) -> Date {
            cal.date(byAdding: .day, value: days, to: today) ?? today
        }

        let demoOpportunities: [Opportunity] = [
            Opportunity(
                externalKey: "\(demoKeyPrefix)gov_strong",
                title: "[DEMO] Graduate Combined Administrative Exam",
                organisation: "Sample Central Commission",
                category: .governmentRecruitment,
                kind: .examination,
                sector: .centralGovernment,
                summary: "DEMO fixture for testing Strong Match / Conditional eligibility, deadline alerts, and calendar dots. Not a real vacancy.",
                requiredMinQualification: .undergraduate,
                requiredSubjects: [],
                allowsFinalYear: true,
                allowsAwaitingResults: false,
                minAge: 18,
                maxAge: 32,
                ageCutOffDate: plusDays(30),
                ageRelaxationNote: "Sample relaxation note: verify official rules.",
                eligibleStates: ["All India"],
                domicileRequired: false,
                requiredSkills: ["Analytical thinking", "Logical reasoning", "General knowledge"],
                relatedInterests: ["Government administration"],
                vacancyDetails: "DEMO — sample placeholder only",
                applicationStartDate: plusDays(-5),
                applicationEndDate: plusDays(3),
                examinationDate: plusDays(28),
                selectionStages: ["Preliminary Exam", "Main Exam", "Document Verification"],
                applicationFeeNote: "DEMO — refer to real official PDF",
                salaryNote: "DEMO — sample placeholder only",
                officialNotificationURL: "https://www.upsc.gov.in",
                officialApplicationURL: "https://www.upsc.gov.in",
                sourcePublicationDate: plusDays(-6),
                lastVerifiedDate: Date(),
                verificationStatus: .unverified,
                isOfficialGovernmentSource: false
            ),
            Opportunity(
                externalKey: "\(demoKeyPrefix)exam_defence",
                title: "[DEMO] Officer Entry Aptitude Examination",
                organisation: "Sample Defence Exam Board",
                category: .competitiveExamination,
                kind: .examination,
                sector: .defenceEntrance,
                summary: "DEMO fixture for testing competitive exam category styling and upcoming exam reminders. Not a real vacancy.",
                requiredMinQualification: .undergraduate,
                requiredSubjects: [],
                allowsFinalYear: true,
                minAge: 20,
                maxAge: 26,
                ageCutOffDate: plusDays(40),
                eligibleStates: ["All India"],
                domicileRequired: false,
                requiredSkills: ["Numerical aptitude", "English"],
                relatedInterests: ["Defence"],
                applicationStartDate: plusDays(0),
                applicationEndDate: plusDays(7),
                examinationDate: plusDays(45),
                selectionStages: ["Written Test", "Interview & Medical"],
                officialNotificationURL: "https://afcat.cdac.in",
                officialApplicationURL: "https://afcat.cdac.in",
                sourcePublicationDate: plusDays(-2),
                lastVerifiedDate: Date(),
                verificationStatus: .unverified,
                isOfficialGovernmentSource: false
            ),
            Opportunity(
                externalKey: "\(demoKeyPrefix)corp_aptitude",
                title: "[DEMO] Graduate Software & Aptitude Assessment",
                organisation: "Sample IT Careers",
                category: .corporateRecruitment,
                kind: .aptitudeAssessment,
                sector: .corporateExam,
                summary: "DEMO fixture for testing corporate assessment filtering and Skills matching. Not a real job posting.",
                requiredMinQualification: .undergraduate,
                requiredSubjects: [],
                allowsFinalYear: true,
                minAge: 18,
                maxAge: 35,
                eligibleStates: ["All India"],
                domicileRequired: false,
                requiredSkills: ["Programming", "Logical reasoning", "Communication"],
                relatedInterests: ["IT", "Technology"],
                applicationStartDate: plusDays(-3),
                applicationEndDate: plusDays(12),
                examinationDate: plusDays(20),
                selectionStages: ["Online Aptitude Test", "Technical Interview"],
                officialNotificationURL: "https://www.tcs.com/careers/india",
                officialApplicationURL: "https://www.tcs.com/careers/india",
                sourcePublicationDate: plusDays(-3),
                lastVerifiedDate: Date(),
                verificationStatus: .unverified,
                isOfficialGovernmentSource: false
            ),
            Opportunity(
                externalKey: "\(demoKeyPrefix)state_domicile",
                title: "[DEMO] State Clerical Recruitment Test",
                organisation: "Sample State Service Commission",
                category: .governmentRecruitment,
                kind: .directVacancy,
                sector: .stateGovernment,
                summary: "DEMO fixture for testing Domicile & Missing-Criteria eligibility messages. Not a real vacancy.",
                requiredMinQualification: .twelfthPass,
                allowsFinalYear: nil,
                minAge: 18,
                maxAge: 30,
                eligibleStates: ["Tamil Nadu"],
                domicileRequired: true,
                requiredSkills: ["Computer knowledge", "Tamil"],
                relatedInterests: ["Government administration"],
                applicationStartDate: plusDays(-10),
                applicationEndDate: plusDays(1),
                examinationDate: plusDays(35),
                officialNotificationURL: "https://www.tnpsc.gov.in",
                officialApplicationURL: "https://www.tnpsc.gov.in",
                sourcePublicationDate: plusDays(-10),
                lastVerifiedDate: Date(),
                verificationStatus: .unverified,
                isOfficialGovernmentSource: false
            ),
            Opportunity(
                externalKey: "\(demoKeyPrefix)incomplete_info",
                title: "[DEMO] Imported Notice (Incomplete Criteria)",
                organisation: "Sample Public Portal",
                category: .governmentRecruitment,
                kind: .directVacancy,
                sector: .publicSector,
                summary: "DEMO fixture verifying how ExamAlert honestly displays 'Insufficient information' when PDF criteria are missing.",
                requiredMinQualification: nil,
                minAge: nil,
                maxAge: nil,
                applicationEndDate: plusDays(10),
                officialNotificationURL: "https://www.ibps.in",
                officialApplicationURL: "https://www.ibps.in",
                sourcePublicationDate: plusDays(-1),
                lastVerifiedDate: Date(),
                verificationStatus: .unverified,
                isOfficialGovernmentSource: false
            )
        ]

        for opp in demoOpportunities {
            context.insert(opp)
        }

        // Sample tracked applications (to test Swift Charts & Tracker)
        let app1 = ApplicationRecord(
            status: .applied,
            applicationNumber: "DEMO-2026-101",
            applicationDate: plusDays(-2),
            paymentConfirmed: true,
            examinationDate: plusDays(28),
            examinationCentre: "Sample Exam Centre",
            personalNotes: "DEMO record — safe to remove anytime.",
            userConfirmedSubmission: true
        )
        app1.opportunity = demoOpportunities[0]
        context.insert(app1)

        let app2 = ApplicationRecord(
            status: .applicationInProgress,
            personalNotes: "DEMO draft — testing Preparing stage in chart.",
            userConfirmedSubmission: false
        )
        app2.opportunity = demoOpportunities[2]
        context.insert(app2)

        let app3 = ApplicationRecord(
            status: .admitCardAwaited,
            applicationNumber: "DEMO-2026-205",
            paymentConfirmed: true,
            examinationDate: plusDays(45),
            personalNotes: "DEMO record — testing Exam Ready stage in chart.",
            userConfirmedSubmission: true
        )
        app3.opportunity = demoOpportunities[1]
        context.insert(app3)

        // Sample custom calendar events
        let event1 = RecruitmentEvent(
            title: "[DEMO] Admit Card Check",
            eventType: .admitCardUpdate,
            date: cal.date(bySettingHour: 10, minute: 0, second: 0, of: plusDays(5)) ?? plusDays(5),
            isAllDay: false,
            notes: "DEMO event — verify calendar dot colors and upcoming list.",
            isCustom: true
        )
        let event2 = RecruitmentEvent(
            title: "[DEMO] Mock Interview Practice",
            eventType: .interview,
            date: cal.date(bySettingHour: 14, minute: 0, second: 0, of: plusDays(9)) ?? plusDays(9),
            isAllDay: false,
            notes: "DEMO event.",
            isCustom: true
        )
        context.insert(event1)
        context.insert(event2)

        try? context.save()
        if let profile {
            PersistenceController.recalculateAllEligibility(context: context, profile: profile)
        }

        return (demoOpportunities.count, 3, 2)
    }

    static func clearDemoData(context: ModelContext) {
        let opportunities = (try? context.fetch(FetchDescriptor<Opportunity>())) ?? []
        let demoOpps = opportunities.filter { $0.externalKey.hasPrefix(demoKeyPrefix) }
        for opp in demoOpps {
            NotificationManager.shared.removeReminders(for: opp.id)
            context.delete(opp)
        }

        let events = (try? context.fetch(FetchDescriptor<RecruitmentEvent>())) ?? []
        for ev in events where ev.title.hasPrefix("[DEMO]") {
            if let id = ev.reminderIdentifier {
                NotificationManager.shared.removeEventReminder(identifier: id)
            }
            context.delete(ev)
        }

        try? context.save()
    }
}
