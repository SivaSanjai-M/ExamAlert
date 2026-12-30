import SwiftUI
import SwiftData

struct OpportunityDetailView: View {
    @Bindable var opportunity: Opportunity
    let profile: UserProfile

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var notificationManager: NotificationManager
    @Query private var reminderPrefs: [NotificationPreference]

    @State private var showPDFSheet = false
    @State private var showEligibilitySheet = false
    @State private var activeBrowserURL: IdentifiableBrowserURL?
    @State private var showReminderAlert = false
    @State private var showPermissionExplainAlert = false
    @State private var showDeleteConfirm = false
    @State private var reminderStatusMessage = ""
    @State private var saveTrigger = 0

    private var liveEvaluation: EligibilityEvaluationResult {
        EligibilityEngine.evaluate(profile: profile.makeSnapshot(), opportunity: opportunity.makeSnapshot())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                headerCard

                if opportunity.hasIncompleteInformation || opportunity.verificationStatus != .officialVerified {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "exclamationmark.shield.fill")
                            .foregroundStyle(.orange)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(opportunity.verificationStatus.rawValue)
                                .font(.caption.weight(.bold))
                            Text("Some fields may be incomplete. Always verify against the official recruitment notification before applying.")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(Color.orange.opacity(0.11), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                // Eligibility Match Card
                Button {
                    showEligibilitySheet = true
                } label: {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            MatchStatusBadge(status: liveEvaluation.status)
                            Spacer()
                            Text("View breakdown")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppPalette.primary)
                            Image(systemName: "chevron.right")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(AppPalette.primary)
                        }
                        Text(liveEvaluation.summary)
                            .font(.subheadline)
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                        if let firstReason = liveEvaluation.reasons.first {
                            Text("• \(firstReason)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .surfaceCard()
                }
                .buttonStyle(PressableScaleButtonStyle())

                // Action Bar
                actionButtonsGrid

                // Key Dates
                VStack(alignment: .leading, spacing: 10) {
                    Label("Important Dates", systemImage: "calendar.badge.clock")
                        .font(.headline)
                    Divider()
                    detailRow("Application Starts", opportunity.applicationStartDate.map { DateFormatting.shortDate.string(from: $0) } ?? "Not announced")
                    detailRow("Application Closes", opportunity.applicationEndDate.map { DateFormatting.shortDate.string(from: $0) } ?? "Not announced")
                    detailRow("Examination Date", opportunity.examinationDate.map { DateFormatting.shortDate.string(from: $0) } ?? "To be announced")
                }
                .surfaceCard()

                // Eligibility & Vacancy Specs
                VStack(alignment: .leading, spacing: 10) {
                    Label("Recruitment Details", systemImage: "doc.text.fill")
                        .font(.headline)
                    Divider()
                    detailRow("Type", opportunity.kind.displayName)
                    detailRow("Sector", opportunity.sector.rawValue)
                    detailRow("Qualification", opportunity.requiredMinQualification?.rawValue ?? "Verify in PDF")
                    detailRow("Age Limit", ageRangeText)
                    if let vacancy = opportunity.vacancyDetails {
                        detailRow("Vacancies", vacancy)
                    }
                    if let fee = opportunity.applicationFeeNote {
                        detailRow("Application Fee", fee)
                    }
                    if let salary = opportunity.salaryNote {
                        detailRow("Salary / Pay", salary)
                    }
                }
                .surfaceCard()

                if !opportunity.summary.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Overview", systemImage: "text.alignleft")
                            .font(.headline)
                        Text(opportunity.summary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .surfaceCard()
                }

                if !opportunity.selectionStages.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Selection Stages", systemImage: "list.number")
                            .font(.headline)
                        ForEach(Array(opportunity.selectionStages.enumerated()), id: \.offset) { index, stage in
                            HStack(spacing: 10) {
                                Text("\(index + 1)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 22, height: 22)
                                    .background(AppPalette.primary, in: Circle())
                                Text(stage)
                                    .font(.subheadline)
                            }
                        }
                    }
                    .surfaceCard()
                }

                // Official Links & Source Verification
                VStack(alignment: .leading, spacing: 10) {
                    Label("Source & Verification", systemImage: "checkmark.shield.fill")
                        .font(.headline)
                    Divider()
                    detailRow("Published", opportunity.sourcePublicationDate.map { DateFormatting.shortDate.string(from: $0) } ?? "Not stated")
                    detailRow("Last Verified", opportunity.lastVerifiedDate.map { DateFormatting.shortDate.string(from: $0) } ?? "Not yet verified")

                    if let pdfURL = resolvedPDFURL {
                        Button {
                            showPDFSheet = true
                        } label: {
                            Label(opportunity.localPDFPath != nil ? "Read Attached PDF Notification" : "Open Official Notification PDF", systemImage: "doc.richtext.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppPalette.primary)
                    }

                    if let appURLString = opportunity.officialApplicationURL, let url = URL(string: appURLString) {
                        Button {
                            activeBrowserURL = IdentifiableBrowserURL(url: url)
                        } label: {
                            Label("Open Official Application Website", systemImage: "arrow.up.right.square.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .surfaceCard()

                DisclaimerCalloutView()
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .background(AppPalette.groupedBackground)
        .navigationTitle(opportunity.organisation)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Image(systemName: "trash")
                }
                .accessibilityLabel("Delete notification")
            }
        }
        .confirmationDialog("Remove this notification?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                deleteOpportunity()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes the saved notification, its local reminders, and any linked tracker record from this device.")
        }
        .sensoryFeedback(.success, trigger: saveTrigger)
        .sheet(item: $activeBrowserURL) { item in
            InAppBrowserSheet(url: item.url)
                .ignoresSafeArea()
        }
        .sheet(isPresented: $showPDFSheet) {
            if let pdfURL = resolvedPDFURL {
                PDFDocumentSheet(title: opportunity.title, url: pdfURL)
            }
        }
        .sheet(isPresented: $showEligibilitySheet) {
            EligibilityBreakdownView(opportunity: opportunity, evaluation: liveEvaluation)
        }
        .alert("Enable Reminders?", isPresented: $showPermissionExplainAlert) {
            Button("Not Now", role: .cancel) {}
            Button("Allow Notifications") {
                Task {
                    let granted = await notificationManager.requestAuthorization()
                    if granted {
                        await scheduleOpportunityReminders()
                    } else {
                        reminderStatusMessage = "Notification permission was denied. You can enable it anytime in iOS Settings."
                        showReminderAlert = true
                    }
                }
            }
        } message: {
            Text("ExamAlert sends local reminders before application deadlines, openings, and upcoming exams. No account or server is required.")
        }
        .alert("Reminders", isPresented: $showReminderAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(reminderStatusMessage)
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                CategoryPill(category: opportunity.category)
                Spacer()
                DeadlinePill(date: opportunity.applicationEndDate)
            }
            Text(opportunity.title)
                .font(.title3.weight(.bold))
            Text(opportunity.organisation)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .surfaceCard()
    }

    private var actionButtonsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            actionTile(
                title: opportunity.isSaved ? "Saved" : "Save",
                icon: opportunity.isSaved ? "bookmark.fill" : "bookmark",
                tint: AppPalette.primary
            ) {
                toggleSave()
            }
            actionTile(
                title: opportunity.activeApplication != nil ? "Tracking" : "Track",
                icon: opportunity.activeApplication != nil ? "checkmark.circle.fill" : "plus.circle.fill",
                tint: AppPalette.corporate
            ) {
                trackOpportunity()
            }
            actionTile(
                title: "Remind",
                icon: "bell.badge.fill",
                tint: AppPalette.exam
            ) {
                handleReminderTap()
            }
        }
    }

    private func actionTile(title: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundStyle(tint)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(AppPalette.cardBackground, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(AppPalette.subtleSeparator, lineWidth: 0.7)
            )
        }
        .buttonStyle(PressableScaleButtonStyle())
    }

    private var resolvedPDFURL: URL? {
        if let path = opportunity.localPDFPath, FileManager.default.fileExists(atPath: path) {
            return URL(fileURLWithPath: path)
        }
        if let urlStr = opportunity.officialNotificationURL, let url = URL(string: urlStr) {
            return url
        }
        return nil
    }

    private var ageRangeText: String {
        switch (opportunity.minAge, opportunity.maxAge) {
        case let (low?, high?): "\(low)–\(high) years"
        case let (low?, nil): "\(low)+ years"
        case let (nil, high?): "Up to \(high) years"
        case (nil, nil): "Verify in PDF"
        }
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 118, alignment: .leading)
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.primary)
            Spacer()
        }
    }

    private func toggleSave() {
        if let existing = opportunity.savedRecords.first {
            modelContext.delete(existing)
        } else {
            let saved = SavedOpportunity()
            saved.opportunity = opportunity
            modelContext.insert(saved)
        }
        try? modelContext.save()
        saveTrigger += 1
    }

    private func trackOpportunity() {
        if opportunity.activeApplication == nil {
            let record = ApplicationRecord(status: .interested)
            record.opportunity = opportunity
            record.examinationDate = opportunity.examinationDate
            modelContext.insert(record)
            try? modelContext.save()
            saveTrigger += 1
        }
    }

    private func handleReminderTap() {
        Task {
            await notificationManager.refreshAuthorizationStatus()
            switch notificationManager.authorizationStatus {
            case .notDetermined:
                showPermissionExplainAlert = true
            case .authorized, .provisional, .ephemeral:
                await scheduleOpportunityReminders()
            default:
                reminderStatusMessage = "Notifications are currently disabled. Enable them in iOS Settings to receive reminders."
                showReminderAlert = true
            }
        }
    }

    private func scheduleOpportunityReminders() async {
        // Respect user preferences even when ALL reminder types are turned off.
        let effectiveEnabled: Set<ReminderType>
        if reminderPrefs.isEmpty {
            effectiveEnabled = Set(ReminderType.allCases)
        } else {
            effectiveEnabled = Set(reminderPrefs.filter(\.isEnabled).map(\.type))
        }
        if effectiveEnabled.isEmpty {
            notificationManager.removeReminders(for: opportunity.id)
            reminderStatusMessage = "All reminder types are turned off. Enable at least one in Profile → Settings → Notifications."
            showReminderAlert = true
            return
        }
        let count = await notificationManager.scheduleReminders(for: opportunity, enabledTypes: effectiveEnabled)
        reminderStatusMessage = count > 0
            ? "Scheduled \(count) local reminder(s) based on your notification preferences."
            : "No future dates are available to schedule reminders for this notification."
        showReminderAlert = true
    }

    private func deleteOpportunity() {
        notificationManager.removeReminders(for: opportunity.id)
        if let path = opportunity.localPDFPath {
            try? FileManager.default.removeItem(atPath: path)
        }
        modelContext.delete(opportunity)
        try? modelContext.save()
        dismiss()
    }
}
