import SwiftUI

struct OnboardingBasicStep: View {
    @Binding var draft: ProfileDraft

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Full Name (Optional)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                TextField("e.g., Arjun Kumar", text: $draft.fullName)
                    .textContentType(.name)
                    .padding(12)
                    .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .surfaceCard()

            VStack(alignment: .leading, spacing: 12) {
                Toggle("Include Date of Birth for Age Checks", isOn: $draft.includeDOB.animation(AppAnimation.snappy))
                    .font(.subheadline.weight(.medium))

                if draft.includeDOB {
                    DatePicker(
                        "Date of Birth",
                        selection: $draft.dateOfBirth,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)

                    if let detailed = AgeCalculator.detailedAge(from: draft.dateOfBirth) {
                        HStack(spacing: 10) {
                            Image(systemName: "birthday.cake.fill")
                                .foregroundStyle(AppPalette.primary)
                            Text("Calculated age: **\(detailed.years) years, \(detailed.months) months**")
                                .font(.subheadline)
                            Spacer()
                        }
                        .padding(12)
                        .background(AppPalette.primary.opacity(0.09), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    }
                }
            }
            .surfaceCard()

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Gender (Optional)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("Used only where relevant")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                FlowLayout {
                    ForEach(GenderOption.allCases) { option in
                        SelectableChip(title: option.rawValue, isSelected: draft.gender == option) {
                            draft.gender = option
                        }
                    }
                }
            }
            .surfaceCard()

            VStack(alignment: .leading, spacing: 12) {
                Text("Location & Domicile")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Picker("State / UT", selection: $draft.state) {
                    Text("Select later").tag("")
                    ForEach(IndianRegionsData.selectableStates, id: \.self) { state in
                        Text(state).tag(state)
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                TextField("District (optional)", text: $draft.district)
                    .padding(12)
                    .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                Picker("Domicile State (if different)", selection: $draft.domicileState) {
                    Text("Same as State").tag("")
                    ForEach(IndianRegionsData.selectableStates, id: \.self) { state in
                        Text(state).tag(state)
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                Picker("Category (Optional, for relaxation notes)", selection: $draft.reservationCategory) {
                    ForEach(IndianRegionsData.reservationCategories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .surfaceCard()

            DisclaimerCalloutView(text: "ExamAlert never asks for Aadhaar number, PAN, bank details, OTPs, or passwords. Every field can be edited or removed later.")
        }
    }
}
