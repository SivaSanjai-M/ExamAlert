import SwiftUI
import SwiftData

struct OfficialPortalsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var coordinator: AppCoordinator
    @Query(sort: \OpportunitySource.categoryRaw, order: .forward) private var sources: [OpportunitySource]
    @Query private var profiles: [UserProfile]

    @State private var showAddFeed = false
    @State private var feedName = ""
    @State private var feedURL = ""
    @State private var portalURL = ""
    @State private var feedCategory: OpportunityCategory = .governmentRecruitment
    @State private var feedSector: OpportunitySector = .centralGovernment
    @State private var feedFormat: SourceFeedSupport = .rssFeed
    @State private var syncMessage: String?
    @State private var activeBrowserURL: IdentifiableBrowserURL?

    var body: some View {
        List {
            Section {
                Text("ExamAlert runs 100% locally with no backend or API keys. Portals without a permitted RSS, JSON, or static HTML feed are clearly marked and open right inside the in-app browser.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let syncMessage {
                Section {
                    Label(syncMessage, systemImage: "info.circle.fill")
                        .font(.caption)
                        .foregroundStyle(AppPalette.primary)
                }
            }

            ForEach(OpportunityCategory.allCases) { category in
                let categorySources = sources.filter { $0.category == category }
                if !categorySources.isEmpty {
                    Section(category.displayName) {
                        ForEach(categorySources) { source in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .top, spacing: 10) {
                                    RoundedIconBadge(systemImage: source.category.systemImage, tint: source.category.tintColor, size: 36)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(source.name)
                                            .font(.subheadline.weight(.semibold))
                                        Text(source.feedSupport.rawValue)
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(source.feedSupport == .manualPortalOnly ? Color.secondary : AppPalette.matchStrong)
                                    }
                                    Spacer()
                                    if let url = URL(string: source.officialPortalURL) {
                                        Button {
                                            activeBrowserURL = IdentifiableBrowserURL(url: url)
                                        } label: {
                                            Image(systemName: "arrow.up.right.square")
                                                .font(.title3)
                                                .foregroundStyle(AppPalette.primary)
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel("Open \(source.shortName) portal in app")
                                    }
                                }

                                if !source.sourceDescription.isEmpty {
                                    Text(source.sourceDescription)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                if let err = source.lastErrorMessage {
                                    Text("Last error: \(err)")
                                        .font(.caption2)
                                        .foregroundStyle(.red)
                                } else if let last = source.lastSuccessfulSyncAt {
                                    Text("Last synced: \(DateFormatting.shortDate.string(from: last))")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                let item = categorySources[index]
                                if !item.isOfficial {
                                    modelContext.delete(item)
                                }
                            }
                            try? modelContext.save()
                        }
                    }
                }
            }
        }
        .navigationTitle("Official Portals")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    Button {
                        Task {
                            await coordinator.performForegroundRefresh(context: modelContext, profile: profiles.first)
                            if let summary = coordinator.lastSyncSummary {
                                syncMessage = "Checked \(summary.totalProvidersChecked) source(s): \(summary.newlyAddedCount) added, \(summary.manualOnlyCount) require manual portal checks."
                            }
                        }
                    } label: {
                        if coordinator.isSyncing {
                            ProgressView()
                        } else {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                    .disabled(coordinator.isSyncing)

                    Button {
                        showAddFeed = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Connect RSS or JSON feed")
                }
            }
        }
        .sheet(item: $activeBrowserURL) { item in
            InAppBrowserSheet(url: item.url)
                .ignoresSafeArea()
        }
        .sheet(isPresented: $showAddFeed) {
            NavigationStack {
                Form {
                    Section("Connect Permitted Feed") {
                        TextField("Source Name", text: $feedName)
                        Picker("Category", selection: $feedCategory) {
                            ForEach(OpportunityCategory.allCases) { cat in
                                Text(cat.shortName).tag(cat)
                            }
                        }
                        Picker("Sector", selection: $feedSector) {
                            ForEach(OpportunitySector.allCases) { sec in
                                Text(sec.rawValue).tag(sec)
                            }
                        }
                        Picker("Feed Type", selection: $feedFormat) {
                            Text("Official RSS / Atom Feed").tag(SourceFeedSupport.rssFeed)
                            Text("Structured JSON Feed").tag(SourceFeedSupport.jsonEndpoint)
                            Text("Public Web Page (Best Effort)").tag(SourceFeedSupport.publicWebPage)
                        }
                        TextField("Feed URL (https://…)", text: $feedURL)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        TextField("Official Portal URL (optional)", text: $portalURL)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    Section {
                        Text("Only connect feeds whose terms permit automated reading. No authentication, CAPTCHA bypass, or scraping is performed.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .navigationTitle("Add Feed Source")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Cancel") { showAddFeed = false }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save") {
                            saveCustomFeed()
                            showAddFeed = false
                        }
                        .fontWeight(.semibold)
                        .disabled(feedName.trimmingCharacters(in: .whitespaces).isEmpty || feedURL.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
        }
    }

    private func saveCustomFeed() {
        let cleanName = feedName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanFeed = feedURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPortal = portalURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let key = "custom_\(cleanName.lowercased().replacingOccurrences(of: " ", with: "_"))_\(Int(Date().timeIntervalSince1970))"

        let source = OpportunitySource(
            providerKey: key,
            name: cleanName,
            shortName: cleanName,
            category: feedCategory,
            sector: feedSector,
            officialPortalURL: cleanPortal.isEmpty ? cleanFeed : cleanPortal,
            feedURL: cleanFeed,
            feedSupport: feedFormat,
            sourceDescription: "User-configured \(feedFormat.rawValue).",
            isOfficial: false
        )
        modelContext.insert(source)
        try? modelContext.save()
        feedName = ""
        feedURL = ""
        portalURL = ""
    }
}
