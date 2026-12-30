import SwiftUI
import Charts

struct MetricTile: View {
    let title: String
    let value: String
    let systemImage: String
    let tint: Color

    var body: some View {
        HStack(spacing: 12) {
            RoundedIconBadge(systemImage: systemImage, tint: tint, size: 40)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.title2.weight(.bold))
                    .contentTransition(.numericText())
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .surfaceCard(padding: 12, cornerRadius: 16)
    }
}

struct QuickActionPill: View {
    let title: String
    let systemImage: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: systemImage)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(AppPalette.cardBackground, in: Capsule(style: .continuous))
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(AppPalette.subtleSeparator, lineWidth: 0.7)
            )
        }
        .buttonStyle(PressableScaleButtonStyle())
    }
}

struct OpportunitySummaryCard: View {
    let opportunity: Opportunity

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                CategoryPill(category: opportunity.category)
                Spacer()
                if opportunity.isSaved {
                    Image(systemName: "bookmark.fill")
                        .font(.caption)
                        .foregroundStyle(AppPalette.primary)
                }
                DeadlinePill(date: opportunity.applicationEndDate)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(opportunity.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(opportunity.organisation)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 8) {
                if let assessment = opportunity.latestAssessment {
                    MatchStatusBadge(status: assessment.status, compact: true)
                } else {
                    MatchStatusBadge(status: .insufficientInformation, compact: true)
                }
                Spacer()
                Text(opportunity.kind.displayName)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .surfaceCard()
    }
}

struct DeadlineCountdownCard: View {
    let opportunity: Opportunity

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            DeadlinePill(date: opportunity.applicationEndDate)
            Text(opportunity.title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Text(opportunity.organisation)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer(minLength: 0)
            if let end = opportunity.applicationEndDate {
                Text("Closes \(DateFormatting.compactDayMonth.string(from: end))")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 185, height: 128, alignment: .leading)
        .surfaceCard(padding: 14, cornerRadius: 16)
    }
}

struct JourneySummaryCard: View {
    let applications: [ApplicationRecord]

    private var groupedCounts: [(group: String, count: Int, color: Color)] {
        let grouped = Dictionary(grouping: applications, by: { $0.status.stageGroup })
        let order: [(String, Color)] = [
            ("Preparing", .orange),
            ("Submitted", AppPalette.primary),
            ("Exam Ready", AppPalette.exam),
            ("Awaiting Result", .purple),
            ("Shortlisted", .teal),
            ("Selected", AppPalette.matchStrong),
            ("Closed", .secondary)
        ]
        return order.compactMap { label, color in
            guard let count = grouped[label]?.count, count > 0 else { return nil }
            return (label, count, color)
        }
    }

    var body: some View {
        HStack(spacing: 16) {
            Chart(groupedCounts, id: \.group) { item in
                SectorMark(
                    angle: .value("Count", item.count),
                    innerRadius: .ratio(0.62),
                    angularInset: 2
                )
                .foregroundStyle(item.color)
                .cornerRadius(4)
            }
            .frame(width: 96, height: 96)

            VStack(alignment: .leading, spacing: 6) {
                ForEach(groupedCounts.prefix(4), id: \.group) { item in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(item.color)
                            .frame(width: 8, height: 8)
                        Text(item.group)
                            .font(.caption)
                            .foregroundStyle(.primary)
                        Spacer()
                        Text("\(item.count)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .surfaceCard()
    }
}
