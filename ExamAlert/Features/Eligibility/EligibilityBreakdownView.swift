import SwiftUI

struct EligibilityBreakdownView: View {
    let opportunity: Opportunity
    let evaluation: EligibilityEvaluationResult
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    VStack(alignment: .leading, spacing: 10) {
                        MatchStatusBadge(status: evaluation.status)
                        Text(opportunity.title)
                            .font(.headline)
                        Text(evaluation.summary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .surfaceCard()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Criteria Evaluation")
                            .font(.headline)
                        ForEach(evaluation.checks) { check in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: check.outcome.systemImage)
                                    .foregroundStyle(color(for: check.outcome))
                                    .padding(.top, 2)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(check.criterion)
                                        .font(.subheadline.weight(.semibold))
                                    Text(check.explanation)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            if check.id != evaluation.checks.last?.id {
                                Divider()
                            }
                        }
                    }
                    .surfaceCard()

                    if !evaluation.manualVerificationItems.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Verify Manually in Official PDF", systemImage: "checklist")
                                .font(.headline)
                                .foregroundStyle(.orange)
                            ForEach(evaluation.manualVerificationItems, id: \.self) { item in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "circle")
                                        .font(.caption2)
                                        .foregroundStyle(.orange)
                                        .padding(.top, 4)
                                    Text(item)
                                        .font(.caption)
                                        .foregroundStyle(.primary)
                                }
                            }
                        }
                        .surfaceCard()
                    }

                    if !evaluation.caveats.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Important Notes", systemImage: "info.circle.fill")
                                .font(.headline)
                            ForEach(evaluation.caveats, id: \.self) { note in
                                Text("• \(note)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .surfaceCard()
                    }

                    DisclaimerCalloutView(text: "ExamAlert does not guarantee eligibility or selection. Official recruitment notifications and their cut-off dates are always the final authority.")
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, 12)
            }
            .background(AppPalette.groupedBackground)
            .navigationTitle("Eligibility Breakdown")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func color(for outcome: EligibilityCheckItem.Outcome) -> Color {
        switch outcome {
        case .met: AppPalette.matchStrong
        case .notMet: AppPalette.matchIneligible
        case .conditional: AppPalette.matchConditional
        case .needsVerification: AppPalette.matchUnknown
        }
    }
}
