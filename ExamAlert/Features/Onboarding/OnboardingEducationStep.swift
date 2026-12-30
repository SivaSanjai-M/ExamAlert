import SwiftUI

struct OnboardingEducationStep: View {
    @Binding var draft: ProfileDraft

    private let currentYear = Calendar.current.component(.year, from: Date())
    private var yearRange: [Int] { Array((currentYear - 25)...(currentYear + 6)) }

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Highest Educational Qualification")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                FlowLayout {
                    ForEach(QualificationLevel.allCases) { level in
                        SelectableChip(title: level.rawValue, isSelected: draft.highestQualification == level) {
                            draft.highestQualification = level
                        }
                    }
                }
            }
            .surfaceCard()

            if draft.highestQualification.requiresDegreeDetails {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Degree / Programme Details")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    TextField("Degree name (e.g., B.E., B.Sc., B.Com, M.Sc.)", text: $draft.degreeName)
                        .padding(12)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    TextField("Branch or subject (e.g., Computer Science, Economics)", text: $draft.branchOrSubject)
                        .padding(12)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    TextField("University or institution (optional)", text: $draft.institution)
                        .padding(12)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .surfaceCard()
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Graduation Status")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                VStack(spacing: 8) {
                    ForEach(GraduationStatus.allCases) { status in
                        Button {
                            withAnimation(AppAnimation.snappy) {
                                draft.graduationStatus = status
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: status.systemImage)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(draft.graduationStatus == status ? AppPalette.primary : .secondary)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(status.rawValue)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Text(status.summaryNote)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.leading)
                                }
                                Spacer()
                                Image(systemName: draft.graduationStatus == status ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(draft.graduationStatus == status ? AppPalette.primary : .secondary.opacity(0.5))
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(draft.graduationStatus == status ? AppPalette.primary.opacity(0.08) : AppPalette.elevatedSurface)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .surfaceCard()

            if draft.graduationStatus == .currentlyStudying || draft.graduationStatus == .finalYear {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Current Study Timeline")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    TextField("Current year or semester (e.g., 3rd year / Sem 6)", text: $draft.currentYearOrSemester)
                        .padding(12)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                    HStack(spacing: 12) {
                        Picker("Expected Month", selection: $draft.expectedGraduationMonth) {
                            ForEach(1...12, id: \.self) { m in
                                Text(DateFormatting.monthName(m)).tag(m)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        Picker("Expected Year", selection: $draft.expectedGraduationYear) {
                            ForEach(yearRange, id: \.self) { y in
                                Text(String(y)).tag(y)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
                .surfaceCard()
                .transition(.opacity.combined(with: .move(edge: .top)))
            } else if draft.graduationStatus == .completed || draft.graduationStatus == .awaitingResults {
                VStack(alignment: .leading, spacing: 12) {
                    Text(draft.graduationStatus == .completed ? "Completion Details" : "Expected Result Details")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)

                    HStack(spacing: 12) {
                        Picker("Month", selection: $draft.completionMonth) {
                            ForEach(1...12, id: \.self) { m in
                                Text(DateFormatting.monthName(m)).tag(m)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        Picker("Year", selection: $draft.completionYear) {
                            ForEach(yearRange.reversed(), id: \.self) { y in
                                Text(String(y)).tag(y)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    TextField("Percentage or CGPA (optional)", text: $draft.percentageOrCGPA)
                        .keyboardType(.decimalPad)
                        .padding(12)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .surfaceCard()
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(AppAnimation.snappy, value: draft.highestQualification)
        .animation(AppAnimation.snappy, value: draft.graduationStatus)
    }
}
