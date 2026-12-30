import SwiftUI
import SwiftData

struct DashboardView: View {
    let profile: UserProfile
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var coordinator: AppCoordinator

    @Query(sort: \Opportunity.createdAt, order: .reverse) private var opportunities: [Opportunity]
    @Query(sort: \ApplicationRecord.updatedAt, order: .reverse) private var applications: [ApplicationRecord]
    @Query(sort: \RecruitmentEvent.date, order: .forward) private var customEvents: [RecruitmentEvent]
    @Query private var sources: [OpportunitySource]

    @State private var showAddOpportunity = false
    @State private var showPortals = false

    private var matchingOpportunities: [Opportunity] {
        opportunities
            .filter { !$0.isDeadlinePassed }
            .sorted { lhs, rhs in
                let lOrder = lhs.latestAssessment?.status.sortOrder ?? 3
                let rOrder = rhs.latestAssessment?.status.sortOrder ?? 3
                if lOrder != rOrder { return lOrder < rOrder }
                return lhs.updatedAt > rhs.updatedAt
            }
    }

    private var approachingDeadlines: [Opportunity] {
        opportunities
            .filter { opp in
                guard let days = opp.daysUntilDeadline else { return false }
                return days >= 0 && days <= 14
            }
            .sorted { ($0.applicationEndDate ?? .distantFuture) < ($1.applicationEndDate ?? .distantFuture) }
    }

    private var upcomingExamsCount: Int {
        let now = Calendar.current.startOfDay(for: Date())
        let oppExams = opportunities.filter { ($0.examinationDate ?? .distantPast) >= now }.count
        let eventExams = customEvents.filter { $0.eventType == .examination && $0.date >= now }.count
        return oppExams + eventExams
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    greetingHeader

                    if let summary = coordinator.lastSyncSummary, summary.isLikelyOffline {
                        OfflineBannerView(message: "You appear offline. Showing your saved notifications, deadlines, and profile.")
                    }

                    statsGrid

                    quickActionsRow

                    // Opportunities for you
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderRow(
                            title: "Opportunities for you",
                            subtitle: "Personalised from your saved profile",
                            actionTitle: opportunities.isEmpty ? "Browse Portals" : "See all",
                            action: {
                                if opportunities.isEmpty {
                                    showPortals = true
                                } else {
                                    coordinator.openExplore()
                                }
                            }
                        )

                        if matchingOpportunities.isEmpty {
                            VStack(spacing: 12) {
                                ExamAlertEmptyState(
                                    systemImage: "tray.and.arrow.down.fill",
                                    title: "No notifications saved yet",
                                    message: "Open verified official portals, add a notification with Quick Paste, or load clearly labeled [DEMO] items to test matching, charts, calendar, and alerts.",
                                    tint: AppPalette.primary,
                                    primaryActionTitle: "Load Demo Data to Test",
                                    primaryAction: {
                                        SampleDataSeeder.loadDemoData(context: modelContext, profile: profile)
                                    },
                                    secondaryActionTitle: "Add Notification Manually",
                                    secondaryAction: { showAddOpportunity = true }
                                )
                            }
                            .surfaceCard(padding: 8)
                        } else {
                            ForEach(matchingOpportunities.prefix(3)) { opportunity in
                                NavigationLink {
                                    OpportunityDetailView(opportunity: opportunity, profile: profile)
                                } label: {
                                    OpportunitySummaryCard(opportunity: opportunity)
                                }
                                .buttonStyle(PressableScaleButtonStyle())
                            }
                        }
                    }

                    // Don't miss these
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderRow(
                            title: "Don't miss these",
                            subtitle: "Closing within the next 14 days",
                            actionTitle: "Calendar",
                            action: { coordinator.selectedTab = .calendar }
                        )

                        if approachingDeadlines.isEmpty {
                            HStack(spacing: 12) {
                                RoundedIconBadge(systemImage: "checkmark.circle.fill", tint: AppPalette.matchStrong, size: 38)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("No urgent deadlines")
                                        .font(.subheadline.weight(.semibold))
                                    Text("Saved notifications closing within 14 days will appear here.")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .surfaceCard()
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(approachingDeadlines.prefix(5)) { opp in
                                        NavigationLink {
                                            OpportunityDetailView(opportunity: opp, profile: profile)
                                        } label: {
                                            DeadlineCountdownCard(opportunity: opp)
                                        }
                                        .buttonStyle(PressableScaleButtonStyle())
                                    }
                                }
                            }
                        }
                    }

                    // My recruitment journey
                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeaderRow(
                            title: "My recruitment journey",
                            subtitle: "Actual status from your tracked applications",
                            actionTitle: "Manage",
                            action: { coordinator.selectedTab = .applications }
                        )

                        if applications.isEmpty {
                            HStack(spacing: 12) {
                                RoundedIconBadge(systemImage: "map.fill", tint: AppPalette.exam, size: 38)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Start tracking your first application")
                                        .font(.subheadline.weight(.semibold))
                                    Text("Record application numbers, exam venues, admit cards, and personal notes.")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .surfaceCard()
                        } else {
                            JourneySummaryCard(applications: applications)
                        }
                    }

                    if let lastSync = coordinator.lastSyncSummary {
                        HStack(spacing: 8) {
                            Image(systemName: coordinator.isSyncing ? "arrow.triangle.2.circlepath" : "clock.arrow.circlepath")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("Last checked \(DateFormatting.shortDate.string(from: lastSync.checkedAt)) • \(lastSync.manualOnlyCount) portals use manual checks")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    }

                    DisclaimerCalloutView()
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(AppPalette.groupedBackground)
            .navigationTitle("ExamAlert")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await coordinator.performForegroundRefresh(context: modelContext, profile: profile)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddOpportunity = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                    .accessibilityLabel("Add notification")
                }
            }
            .sheet(isPresented: $showAddOpportunity) {
                AddOpportunitySheet(profile: profile)
            }
            .sheet(isPresented: $showPortals) {
                NavigationStack {
                    OfficialPortalsView()
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                Button("Done") { showPortals = false }
                            }
                        }
                }
            }
        }
    }

    private var greetingHeader: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(DateFormatting.fullDayHeader.string(from: Date()).uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text("\(DateFormatting.greeting()), \(profile.firstName)")
                    .font(.title2.weight(.bold))
            }
            Spacer()
            Button {
                coordinator.selectedTab = .profile
            } label: {
                ProgressRingView(
                    fraction: profile.completenessFraction,
                    lineWidth: 5,
                    size: 46,
                    tint: AppPalette.primary,
                    centerLabel: "\(Int((profile.completenessFraction * 100).rounded()))%"
                )
            }
            .buttonStyle(PressableScaleButtonStyle())
            .accessibilityLabel("Profile completeness")
        }
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            MetricTile(
                title: "Matching",
                value: "\(matchingOpportunities.count)",
                systemImage: "sparkles",
                tint: AppPalette.primary
            )
            MetricTile(
                title: "Tracked",
                value: "\(applications.count)",
                systemImage: "checklist",
                tint: AppPalette.corporate
            )
            MetricTile(
                title: "Closing Soon",
                value: "\(approachingDeadlines.count)",
                systemImage: "alarm.fill",
                tint: .red
            )
            MetricTile(
                title: "Upcoming Exams",
                value: "\(upcomingExamsCount)",
                systemImage: "pencil.and.list.clipboard",
                tint: AppPalette.exam
            )
        }
    }

    private var quickActionsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                QuickActionPill(title: "Explore", systemImage: "safari.fill", tint: AppPalette.government) {
                    coordinator.openExplore()
                }
                QuickActionPill(title: "Applications", systemImage: "checklist", tint: AppPalette.corporate) {
                    coordinator.selectedTab = .applications
                }
                QuickActionPill(title: "Calendar", systemImage: "calendar", tint: AppPalette.exam) {
                    coordinator.selectedTab = .calendar
                }
                QuickActionPill(title: "Update Profile", systemImage: "person.fill", tint: AppPalette.primary) {
                    coordinator.selectedTab = .profile
                }
            }
        }
    }
}
