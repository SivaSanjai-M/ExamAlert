import SwiftUI
import SwiftData

struct ExploreView: View {
    let profile: UserProfile
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var coordinator: AppCoordinator

    @Query(sort: \Opportunity.createdAt, order: .reverse) private var opportunities: [Opportunity]
    @Query(sort: \OpportunitySource.name, order: .forward) private var sources: [OpportunitySource]

    @State private var searchText = ""
    @State private var selectedCategory: OpportunityCategory?
    @State private var onlySaved = false
    @State private var onlyMatching = false
    @State private var showAddOpportunity = false
    @State private var showPortals = false
    @State private var syncBannerMessage: String?

    private var filteredOpportunities: [Opportunity] {
        opportunities.filter { opp in
            if let selectedCategory, opp.category != selectedCategory {
                return false
            }
            if onlySaved && !opp.isSaved {
                return false
            }
            if onlyMatching {
                let status = opp.latestAssessment?.status ?? .insufficientInformation
                if status == .doesNotMeetCriteria {
                    return false
                }
            }
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            if !query.isEmpty {
                let haystack = [
                    opp.title,
                    opp.organisation,
                    opp.category.displayName,
                    opp.sector.rawValue,
                    opp.summary
                ].joined(separator: " ")
                if !haystack.localizedCaseInsensitiveContains(query) {
                    return false
                }
            }
            return true
        }
        .sorted { lhs, rhs in
            let lOrder = lhs.latestAssessment?.status.sortOrder ?? 3
            let rOrder = rhs.latestAssessment?.status.sortOrder ?? 3
            if lOrder != rOrder { return lOrder < rOrder }
            let lEnd = lhs.applicationEndDate ?? .distantFuture
            let rEnd = rhs.applicationEndDate ?? .distantFuture
            return lEnd < rEnd
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    if let syncBannerMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(AppPalette.primary)
                            Text(syncBannerMessage)
                                .font(.caption)
                            Spacer()
                            Button {
                                self.syncBannerMessage = nil
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(12)
                        .background(AppPalette.primary.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    // Category chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            SelectableChip(
                                title: "All",
                                isSelected: selectedCategory == nil,
                                tint: AppPalette.primary
                            ) {
                                selectedCategory = nil
                            }
                            ForEach(OpportunityCategory.allCases) { category in
                                SelectableChip(
                                    title: category.shortName,
                                    systemImage: category.systemImage,
                                    isSelected: selectedCategory == category,
                                    tint: category.tintColor
                                ) {
                                    selectedCategory = (selectedCategory == category) ? nil : category
                                }
                            }
                        }
                    }

                    // Quick toggles
                    HStack(spacing: 8) {
                        SelectableChip(title: "Eligible / Potential", systemImage: "sparkles", isSelected: onlyMatching, tint: AppPalette.matchStrong) {
                            onlyMatching.toggle()
                        }
                        SelectableChip(title: "Saved", systemImage: "bookmark.fill", isSelected: onlySaved, tint: AppPalette.primary) {
                            onlySaved.toggle()
                        }
                        Spacer()
                    }

                    // Official Portals shortcut card
                    Button {
                        showPortals = true
                    } label: {
                        HStack(spacing: 12) {
                            RoundedIconBadge(systemImage: "globe.asia.australia.fill", tint: AppPalette.government, size: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Official Recruitment Portals")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.primary)
                                Text("\(sources.count) verified sources • Connect RSS/JSON feeds")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .surfaceCard(padding: 12, cornerRadius: 16)
                    }
                    .buttonStyle(PressableScaleButtonStyle())

                    if filteredOpportunities.isEmpty {
                        ExamAlertEmptyState(
                            systemImage: opportunities.isEmpty ? "doc.text.magnifyingglass" : "line.3.horizontal.decrease.circle",
                            title: opportunities.isEmpty ? "Ready to Discover" : "No Matching Results",
                            message: opportunities.isEmpty
                                ? "Check verified official portals, pull to refresh connected feeds, or add a recruitment notification to evaluate your eligibility and track deadlines."
                                : "Try clearing your search or category filters to view more saved notifications.",
                            primaryActionTitle: opportunities.isEmpty ? "Add Notification" : "Clear Filters",
                            primaryAction: {
                                if opportunities.isEmpty {
                                    showAddOpportunity = true
                                } else {
                                    searchText = ""
                                    selectedCategory = nil
                                    onlySaved = false
                                    onlyMatching = false
                                }
                            },
                            secondaryActionTitle: opportunities.isEmpty ? "Open Official Portals" : nil,
                            secondaryAction: opportunities.isEmpty ? { showPortals = true } : nil
                        )
                        .surfaceCard(padding: 8)
                    } else {
                        Text("\(filteredOpportunities.count) opportunity(s)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        ForEach(filteredOpportunities) { opp in
                            NavigationLink {
                                OpportunityDetailView(opportunity: opp, profile: profile)
                            } label: {
                                OpportunitySummaryCard(opportunity: opp)
                            }
                            .buttonStyle(PressableScaleButtonStyle())
                        }
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(AppPalette.groupedBackground)
            .navigationTitle("Explore")
            .searchable(text: $searchText, prompt: "Search exams, jobs, organisations…")
            .refreshable {
                await coordinator.performForegroundRefresh(context: modelContext, profile: profile)
                if let summary = coordinator.lastSyncSummary {
                    if summary.isLikelyOffline {
                        syncBannerMessage = "Offline — displaying saved local notifications."
                    } else {
                        syncBannerMessage = "Checked \(summary.totalProvidersChecked) sources: \(summary.newlyAddedCount) new, \(summary.updatedCount) updated, \(summary.manualOnlyCount) manual portals."
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddOpportunity = true
                    } label: {
                        Image(systemName: "plus")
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
            .onAppear {
                if let requested = coordinator.exploreCategoryFilter {
                    selectedCategory = requested
                    coordinator.exploreCategoryFilter = nil
                }
            }
        }
    }
}
