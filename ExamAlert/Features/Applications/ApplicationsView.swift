import SwiftUI
import SwiftData

struct ApplicationsView: View {
    let profile: UserProfile
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var coordinator: AppCoordinator

    @Query(sort: \ApplicationRecord.updatedAt, order: .reverse) private var applications: [ApplicationRecord]
    @State private var selectedGroup: String?

    private var filteredApplications: [ApplicationRecord] {
        guard let selectedGroup else { return applications }
        return applications.filter { $0.status.stageGroup == selectedGroup }
    }

    private var availableGroups: [String] {
        let existing = Set(applications.map { $0.status.stageGroup })
        let order = ["Preparing", "Submitted", "Exam Ready", "Awaiting Result", "Shortlisted", "Selected", "Closed"]
        return order.filter { existing.contains($0) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    if applications.isEmpty {
                        ExamAlertEmptyState(
                            systemImage: "checklist",
                            title: "No Tracked Applications Yet",
                            message: "Open any opportunity in Explore and tap Track to record application numbers, payment confirmations, exam venues, admit cards, and personal notes.",
                            tint: AppPalette.corporate,
                            primaryActionTitle: "Explore Opportunities",
                            primaryAction: {
                                coordinator.openExplore()
                            }
                        )
                        .surfaceCard(padding: 8)
                    } else {
                        ApplicationJourneyChart(applications: applications)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                SelectableChip(title: "All (\(applications.count))", isSelected: selectedGroup == nil) {
                                    selectedGroup = nil
                                }
                                ForEach(availableGroups, id: \.self) { group in
                                    SelectableChip(title: group, isSelected: selectedGroup == group) {
                                        selectedGroup = (selectedGroup == group) ? nil : group
                                    }
                                }
                            }
                        }

                        ForEach(filteredApplications) { record in
                            NavigationLink {
                                ApplicationDetailView(record: record)
                            } label: {
                                ApplicationRowCard(record: record)
                            }
                            .buttonStyle(PressableScaleButtonStyle())
                            .contextMenu {
                                Button(role: .destructive) {
                                    modelContext.delete(record)
                                    try? modelContext.save()
                                } label: {
                                    Label("Remove from Tracker", systemImage: "trash")
                                }
                            }
                        }

                        DisclaimerCalloutView(text: "ExamAlert never submits applications automatically. Update your status here after applying on the official website.")
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(AppPalette.groupedBackground)
            .navigationTitle("My Applications")
        }
    }
}

private struct ApplicationRowCard: View {
    let record: ApplicationRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: record.status.systemImage)
                        .font(.caption.weight(.semibold))
                    Text(record.status.rawValue)
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(record.status.color)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(record.status.color.opacity(0.13), in: Capsule(style: .continuous))

                Spacer()

                if record.paymentConfirmed {
                    Label("Paid", systemImage: "checkmark.circle.fill")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(AppPalette.matchStrong)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(record.opportunity?.title ?? "Tracked Application")
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(record.opportunity?.organisation ?? "Recruitment Authority")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                if !record.applicationNumber.isEmpty {
                    Label(record.applicationNumber, systemImage: "number")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                if let examDate = record.examinationDate ?? record.opportunity?.examinationDate {
                    Label(DateFormatting.shortDate.string(from: examDate), systemImage: "calendar")
                        .font(.caption2)
                        .foregroundStyle(AppPalette.exam)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .surfaceCard()
    }
}
