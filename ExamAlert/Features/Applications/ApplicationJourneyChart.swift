import SwiftUI
import Charts

struct ApplicationJourneyChart: View {
    let applications: [ApplicationRecord]

    private struct StageBucket: Identifiable {
        var id: String { label }
        let label: String
        let count: Int
        let color: Color
    }

    private var buckets: [StageBucket] {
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
            return StageBucket(label: label, count: count, color: color)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Application Stage Breakdown")
                .font(.subheadline.weight(.bold))

            Chart(buckets) { bucket in
                BarMark(
                    x: .value("Count", bucket.count),
                    y: .value("Stage", bucket.label)
                )
                .foregroundStyle(bucket.color)
                .cornerRadius(6)
                .annotation(position: .trailing) {
                    Text("\(bucket.count)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                }
            }
            .chartXAxis(.hidden)
            .frame(height: max(120, CGFloat(buckets.count) * 32))
        }
        .surfaceCard()
    }
}
