import SwiftUI

struct OnboardingReviewStep: View {
    let draft: ProfileDraft
    let onEdit: (OnboardingStep) -> Void

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            reviewCard(title: "Basic Info", icon: "person.fill", step: .basic) {
                detailRow("Name", draft.fullName.isEmpty ? "Not provided" : draft.fullName)
                if draft.includeDOB, let age = AgeCalculator.age(from: draft.dateOfBirth) {
                    detailRow("Age", "\(age) years (\(DateFormatting.shortDate.string(from: draft.dateOfBirth)))")
                } else {
                    detailRow("Date of Birth", "Skipped")
                }
                detailRow("State", draft.state.isEmpty ? "Not specified" : draft.state)
                if !draft.domicileState.isEmpty {
                    detailRow("Domicile", draft.domicileState)
                }
            }

            reviewCard(title: "Education", icon: "graduationcap.fill", step: .education) {
                detailRow("Qualification", draft.highestQualification.rawValue)
                if !draft.degreeName.isEmpty {
                    detailRow("Degree", draft.degreeName)
                }
                if !draft.branchOrSubject.isEmpty {
                    detailRow("Branch", draft.branchOrSubject)
                }
                detailRow("Status", draft.graduationStatus.rawValue)
            }

            reviewCard(title: "Skills & Interests", icon: "sparkles", step: .skillsInterests) {
                detailRow("Skills", draft.allSkills.isEmpty ? "None added yet" : draft.allSkills.joined(separator: ", "))
                detailRow("Interests", draft.allInterests.isEmpty ? "None added yet" : draft.allInterests.joined(separator: ", "))
            }

            reviewCard(title: "Preferred Opportunities", icon: "building.columns.fill", step: .opportunities) {
                let sectors = Array(draft.selectedPrimarySectors) + Array(draft.selectedSecondarySectors)
                detailRow("Focus", sectors.isEmpty ? "All categories" : sectors.sorted().joined(separator: ", "))
                detailRow("Organisations", draft.allOrganisations.isEmpty ? "Any organisation" : draft.allOrganisations.joined(separator: ", "))
            }

            reviewCard(title: "Job Preferences", icon: "slider.horizontal.3", step: .jobPreferences) {
                detailRow("Role Type", draft.roleFocus.rawValue)
                detailRow("Employment", draft.employmentType.rawValue)
                detailRow("Relocation", draft.willingToRelocate ? "Open to relocating" : "Preferred states only")
            }

            DisclaimerCalloutView(text: "Your profile is saved locally on this device using SwiftData. You can change any detail later in the Profile tab, and eligibility evaluations update immediately.")
        }
    }

    private func reviewCard<Content: View>(
        title: String,
        icon: String,
        step: OnboardingStep,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(title, systemImage: icon)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppPalette.primary)
                Spacer()
                Button("Edit") {
                    onEdit(step)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppPalette.primary)
            }
            Divider()
            VStack(alignment: .leading, spacing: 6) {
                content()
            }
        }
        .surfaceCard()
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 96, alignment: .leading)
            Text(value)
                .font(.caption.weight(.medium))
                .foregroundStyle(.primary)
            Spacer()
        }
    }
}
