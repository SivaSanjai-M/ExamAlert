import SwiftUI

struct OnboardingPreferencesStep: View {
    enum Mode {
        case opportunities
        case jobPreferences
    }

    @Binding var draft: ProfileDraft
    let mode: Mode
    @State private var newOrgText = ""

    var body: some View {
        switch mode {
        case .opportunities:
            opportunitiesContent
        case .jobPreferences:
            jobPreferencesContent
        }
    }

    private var opportunitiesContent: some View {
        VStack(spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: 12) {
                Label("Primary Focus (Government & PSU)", systemImage: "building.columns.fill")
                    .font(.headline)
                    .foregroundStyle(AppPalette.government)

                FlowLayout {
                    ForEach(OpportunitySector.allCases.filter(\.isPrimary)) { sector in
                        SelectableChip(
                            title: sector.rawValue,
                            systemImage: sector.systemImage,
                            isSelected: draft.selectedPrimarySectors.contains(sector.rawValue),
                            tint: AppPalette.government
                        ) {
                            toggle(sector.rawValue, in: &draft.selectedPrimarySectors)
                        }
                    }
                }
            }
            .surfaceCard()

            VStack(alignment: .leading, spacing: 12) {
                Label("Secondary Focus (Exams & Corporate)", systemImage: "briefcase.fill")
                    .font(.headline)
                    .foregroundStyle(AppPalette.exam)

                FlowLayout {
                    ForEach(OpportunitySector.allCases.filter { !$0.isPrimary }) { sector in
                        SelectableChip(
                            title: sector.rawValue,
                            systemImage: sector.systemImage,
                            isSelected: draft.selectedSecondarySectors.contains(sector.rawValue),
                            tint: AppPalette.exam
                        ) {
                            toggle(sector.rawValue, in: &draft.selectedSecondarySectors)
                        }
                    }
                }
            }
            .surfaceCard()

            VStack(alignment: .leading, spacing: 12) {
                Text("Preferred Organisations")
                    .font(.headline)

                FlowLayout {
                    ForEach(IndianRegionsData.defaultOrganisations, id: \.self) { org in
                        SelectableChip(
                            title: org,
                            isSelected: draft.selectedOrganisations.contains(org),
                            tint: AppPalette.primary
                        ) {
                            toggle(org, in: &draft.selectedOrganisations)
                        }
                    }
                    ForEach(draft.customOrganisations, id: \.self) { custom in
                        SelectableChip(title: custom, isSelected: true, tint: AppPalette.primary) {
                            draft.customOrganisations.removeAll { $0 == custom }
                        }
                    }
                }

                HStack(spacing: 8) {
                    TextField("Add another organisation…", text: $newOrgText)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .submitLabel(.done)
                        .onSubmit(addCustomOrganisation)
                    Button("Add", action: addCustomOrganisation)
                        .font(.subheadline.weight(.semibold))
                        .disabled(newOrgText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .surfaceCard()
        }
    }

    private var jobPreferencesContent: some View {
        VStack(spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Preferred Job Domains (Optional)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                FlowLayout {
                    ForEach(IndianRegionsData.defaultJobDomains, id: \.self) { domain in
                        SelectableChip(
                            title: domain,
                            isSelected: draft.selectedJobDomains.contains(domain)
                        ) {
                            toggle(domain, in: &draft.selectedJobDomains)
                        }
                    }
                }
            }
            .surfaceCard()

            VStack(alignment: .leading, spacing: 14) {
                Picker("Role Type", selection: $draft.roleFocus) {
                    ForEach(RoleFocusPreference.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                Divider()
                Picker("Employment Type", selection: $draft.employmentType) {
                    ForEach(EmploymentTypePreference.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                Divider()
                Picker("Employment Sector", selection: $draft.sectorPreference) {
                    ForEach(SectorPreference.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                Divider()
                Toggle("Willing to relocate across states", isOn: $draft.willingToRelocate)
            }
            .surfaceCard()

            VStack(alignment: .leading, spacing: 12) {
                Text("Preferred States (Optional)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                FlowLayout {
                    ForEach(IndianRegionsData.statesAndUTs.prefix(16), id: \.self) { state in
                        SelectableChip(
                            title: state,
                            isSelected: draft.preferredStates.contains(state),
                            tint: AppPalette.corporate
                        ) {
                            toggle(state, in: &draft.preferredStates)
                        }
                    }
                }
                Text("More states can be added anytime inside Profile.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .surfaceCard()

            VStack(alignment: .leading, spacing: 12) {
                Text("Optional Filters")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Picker("Minimum Qualification Filter", selection: $draft.preferredMinQualification) {
                    Text("No preference").tag(Optional<QualificationLevel>.none)
                    ForEach(QualificationLevel.allCases) { level in
                        Text(level.rawValue).tag(Optional(level))
                    }
                }

                HStack(spacing: 12) {
                    TextField("Min annual ₹", text: $draft.expectedSalaryMinText)
                        .keyboardType(.numberPad)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    TextField("Max annual ₹", text: $draft.expectedSalaryMaxText)
                        .keyboardType(.numberPad)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                Text("Leaving preferences blank never hides relevant opportunities.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .surfaceCard()
        }
    }

    private func toggle(_ value: String, in set: inout Set<String>) {
        if set.contains(value) {
            set.remove(value)
        } else {
            set.insert(value)
        }
    }

    private func addCustomOrganisation() {
        let trimmed = newOrgText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if !draft.customOrganisations.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) {
            draft.customOrganisations.append(trimmed)
        }
        newOrgText = ""
    }
}
