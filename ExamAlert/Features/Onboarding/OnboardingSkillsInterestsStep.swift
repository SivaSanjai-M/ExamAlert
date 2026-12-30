import SwiftUI

struct OnboardingSkillsInterestsStep: View {
    @Binding var draft: ProfileDraft
    @State private var newSkillText = ""
    @State private var newInterestText = ""

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            // Skills Section
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Skills", systemImage: "hammer.fill")
                        .font(.headline)
                        .foregroundStyle(AppPalette.primary)
                    Spacer()
                    Text("\(draft.allSkills.count) selected")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                FlowLayout {
                    ForEach(IndianRegionsData.defaultSkills, id: \.self) { skill in
                        SelectableChip(
                            title: skill,
                            isSelected: draft.selectedSkills.contains(skill),
                            tint: AppPalette.primary
                        ) {
                            toggle(skill, in: &draft.selectedSkills)
                        }
                    }
                    ForEach(draft.customSkills, id: \.self) { custom in
                        SelectableChip(
                            title: custom,
                            isSelected: true,
                            tint: AppPalette.primary
                        ) {
                            draft.customSkills.removeAll { $0 == custom }
                        }
                    }
                }

                HStack(spacing: 8) {
                    TextField("Add custom skill…", text: $newSkillText)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .submitLabel(.done)
                        .onSubmit(addCustomSkill)
                    Button("Add", action: addCustomSkill)
                        .font(.subheadline.weight(.semibold))
                        .disabled(newSkillText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .surfaceCard()

            // Interests Section (kept distinct from skills)
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("Career Interests", systemImage: "heart.text.square.fill")
                        .font(.headline)
                        .foregroundStyle(AppPalette.corporate)
                    Spacer()
                    Text("\(draft.allInterests.count) selected")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                Text("Pick any field you want to explore — your degree never limits your interests.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                FlowLayout {
                    ForEach(IndianRegionsData.defaultInterests, id: \.self) { interest in
                        SelectableChip(
                            title: interest,
                            isSelected: draft.selectedInterests.contains(interest),
                            tint: AppPalette.corporate
                        ) {
                            toggle(interest, in: &draft.selectedInterests)
                        }
                    }
                    ForEach(draft.customInterests, id: \.self) { custom in
                        SelectableChip(
                            title: custom,
                            isSelected: true,
                            tint: AppPalette.corporate
                        ) {
                            draft.customInterests.removeAll { $0 == custom }
                        }
                    }
                }

                HStack(spacing: 8) {
                    TextField("Add custom interest…", text: $newInterestText)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .submitLabel(.done)
                        .onSubmit(addCustomInterest)
                    Button("Add", action: addCustomInterest)
                        .font(.subheadline.weight(.semibold))
                        .disabled(newInterestText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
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

    private func addCustomSkill() {
        let trimmed = newSkillText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if !draft.customSkills.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) &&
            !draft.selectedSkills.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) {
            draft.customSkills.append(trimmed)
        }
        newSkillText = ""
    }

    private func addCustomInterest() {
        let trimmed = newInterestText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if !draft.customInterests.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) &&
            !draft.selectedInterests.contains(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) {
            draft.customInterests.append(trimmed)
        }
        newInterestText = ""
    }
}
