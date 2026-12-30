import SwiftUI
import SwiftData

struct ProfileEditorSheetContainer: View {
    let profile: UserProfile
    let section: ProfileView.ProfileEditorSheet
    let onSaved: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var draft = ProfileDraft()
    @State private var showAddQualification = false
    @State private var extraLevel: QualificationLevel = .postgraduate
    @State private var extraDegree = ""
    @State private var extraBranch = ""
    @State private var extraStatus: GraduationStatus = .completed

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.md) {
                    switch section {
                    case .basic:
                        OnboardingBasicStep(draft: $draft)
                    case .education:
                        OnboardingEducationStep(draft: $draft)
                        additionalQualificationsSection
                    case .skillsInterests:
                        OnboardingSkillsInterestsStep(draft: $draft)
                    case .opportunities:
                        OnboardingPreferencesStep(draft: $draft, mode: .opportunities)
                    case .jobPreferences:
                        OnboardingPreferencesStep(draft: $draft, mode: .jobPreferences)
                    }
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.vertical, 12)
            }
            .background(AppPalette.groupedBackground)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        applyChanges()
                        onSaved()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                draft = ProfileDraft.from(profile: profile)
            }
        }
    }

    private var title: String {
        switch section {
        case .basic: "Edit Basic Info"
        case .education: "Edit Education"
        case .skillsInterests: "Skills & Interests"
        case .opportunities: "Preferred Opportunities"
        case .jobPreferences: "Job Preferences"
        }
    }

    private var additionalQualificationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Additional Qualifications")
                    .font(.subheadline.weight(.bold))
                Spacer()
                Button {
                    withAnimation(AppAnimation.snappy) {
                        showAddQualification.toggle()
                    }
                } label: {
                    Label(showAddQualification ? "Close" : "Add", systemImage: showAddQualification ? "xmark" : "plus")
                        .font(.caption.weight(.semibold))
                }
            }

            let extras = profile.educationRecords.filter { !$0.isPrimary }
            if extras.isEmpty && !showAddQualification {
                Text("Track extra diplomas, degrees, or certifications here.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(extras) { record in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(record.formattedTitle)
                                .font(.subheadline.weight(.medium))
                            Text(record.graduationStatus.rawValue)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(role: .destructive) {
                            modelContext.delete(record)
                        } label: {
                            Image(systemName: "trash")
                                .font(.caption)
                        }
                    }
                    .padding(10)
                    .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }

            if showAddQualification {
                VStack(alignment: .leading, spacing: 10) {
                    Picker("Level", selection: $extraLevel) {
                        ForEach(QualificationLevel.allCases) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }
                    TextField("Degree / Certificate name", text: $extraDegree)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    TextField("Branch / Subject (optional)", text: $extraBranch)
                        .padding(10)
                        .background(AppPalette.elevatedSurface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    Picker("Status", selection: $extraStatus) {
                        ForEach(GraduationStatus.allCases) { st in
                            Text(st.rawValue).tag(st)
                        }
                    }
                    Button("Save Additional Qualification") {
                        let extra = EducationRecord(
                            level: extraLevel,
                            degreeName: extraDegree.trimmingCharacters(in: .whitespacesAndNewlines),
                            branchOrSubject: extraBranch.trimmingCharacters(in: .whitespacesAndNewlines),
                            graduationStatus: extraStatus,
                            isPrimary: false
                        )
                        extra.profile = profile
                        modelContext.insert(extra)
                        extraDegree = ""
                        extraBranch = ""
                        showAddQualification = false
                    }
                    .buttonStyle(PrimaryCTAButtonStyle(isDisabled: extraDegree.trimmingCharacters(in: .whitespaces).isEmpty))
                    .disabled(extraDegree.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .surfaceCard()
    }

    private func applyChanges() {
        switch section {
        case .basic:
            profile.fullName = draft.fullName.trimmingCharacters(in: .whitespacesAndNewlines)
            profile.dateOfBirth = draft.includeDOB ? draft.dateOfBirth : nil
            profile.gender = draft.gender
            profile.state = draft.state
            profile.district = draft.district.trimmingCharacters(in: .whitespacesAndNewlines)
            profile.domicileState = draft.domicileState.isEmpty ? draft.state : draft.domicileState
            profile.reservationCategory = draft.reservationCategory == "Not specified" ? "" : draft.reservationCategory

        case .education:
            profile.highestQualification = draft.highestQualification
            let record = profile.primaryEducation ?? {
                let r = EducationRecord(isPrimary: true)
                r.profile = profile
                modelContext.insert(r)
                return r
            }()
            record.level = draft.highestQualification
            record.degreeName = draft.degreeName.trimmingCharacters(in: .whitespacesAndNewlines)
            record.branchOrSubject = draft.branchOrSubject.trimmingCharacters(in: .whitespacesAndNewlines)
            record.institution = draft.institution.trimmingCharacters(in: .whitespacesAndNewlines)
            record.graduationStatus = draft.graduationStatus
            record.currentYearOrSemester = draft.currentYearOrSemester.trimmingCharacters(in: .whitespacesAndNewlines)
            record.expectedGraduationMonth = draft.expectedGraduationMonth
            record.expectedGraduationYear = draft.expectedGraduationYear
            record.completionMonth = draft.completionMonth
            record.completionYear = draft.completionYear
            record.percentageOrCGPA = draft.percentageOrCGPA.trimmingCharacters(in: .whitespacesAndNewlines)

        case .skillsInterests:
            let existingSkills = Array(profile.skills)
            profile.skills.removeAll()
            for old in existingSkills { modelContext.delete(old) }
            for name in draft.selectedSkills.sorted() {
                let item = Skill(name: name, isCustom: false)
                item.profile = profile
                modelContext.insert(item)
            }
            for custom in draft.customSkills where !draft.selectedSkills.contains(custom) {
                let item = Skill(name: custom, isCustom: true)
                item.profile = profile
                modelContext.insert(item)
            }
            let existingInterests = Array(profile.interests)
            profile.interests.removeAll()
            for old in existingInterests { modelContext.delete(old) }
            for name in draft.selectedInterests.sorted() {
                let item = Interest(name: name, isCustom: false)
                item.profile = profile
                modelContext.insert(item)
            }
            for custom in draft.customInterests where !draft.selectedInterests.contains(custom) {
                let item = Interest(name: custom, isCustom: true)
                item.profile = profile
                modelContext.insert(item)
            }

        case .opportunities:
            profile.primarySectorPreferences = Array(draft.selectedPrimarySectors).sorted()
            profile.secondarySectorPreferences = Array(draft.selectedSecondarySectors).sorted()
            profile.preferredOrganisations = draft.allOrganisations

        case .jobPreferences:
            profile.preferredJobDomains = Array(draft.selectedJobDomains).sorted()
            profile.roleFocus = draft.roleFocus
            profile.employmentType = draft.employmentType
            profile.sectorPreference = draft.sectorPreference
            profile.preferredStates = Array(draft.preferredStates).sorted()
            profile.willingToRelocate = draft.willingToRelocate
            profile.preferredMinQualification = draft.preferredMinQualification
            profile.expectedSalaryMinAnnual = Int(draft.expectedSalaryMinText.filter(\.isNumber))
            profile.expectedSalaryMaxAnnual = Int(draft.expectedSalaryMaxText.filter(\.isNumber))
        }
    }
}
