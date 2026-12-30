import SwiftUI
import SwiftData

/// Draft value object edited during the 6-step onboarding before saving to SwiftData.
struct ProfileDraft {
    var fullName: String = ""
    var includeDOB: Bool = true
    var dateOfBirth: Date = Calendar.current.date(byAdding: .year, value: -21, to: Date()) ?? Date()
    var gender: GenderOption = .preferNotToSay
    var state: String = ""
    var district: String = ""
    var domicileState: String = ""
    var reservationCategory: String = "Not specified"

    // Step 2: Education
    var highestQualification: QualificationLevel = .undergraduate
    var degreeName: String = ""
    var branchOrSubject: String = ""
    var institution: String = ""
    var graduationStatus: GraduationStatus = .completed
    var currentYearOrSemester: String = ""
    var expectedGraduationMonth: Int = 5
    var expectedGraduationYear: Int = Calendar.current.component(.year, from: Date())
    var completionMonth: Int = 5
    var completionYear: Int = Calendar.current.component(.year, from: Date())
    var percentageOrCGPA: String = ""

    // Step 3: Skills & Interests
    var selectedSkills: Set<String> = []
    var customSkills: [String] = []
    var selectedInterests: Set<String> = []
    var customInterests: [String] = []

    // Step 4: Preferred Opportunities
    var selectedPrimarySectors: Set<String> = []
    var selectedSecondarySectors: Set<String> = []
    var selectedOrganisations: Set<String> = []
    var customOrganisations: [String] = []

    // Step 5: Job Preferences
    var selectedJobDomains: Set<String> = []
    var roleFocus: RoleFocusPreference = .any
    var employmentType: EmploymentTypePreference = .any
    var sectorPreference: SectorPreference = .any
    var preferredStates: Set<String> = []
    var willingToRelocate: Bool = true
    var preferredMinQualification: QualificationLevel? = nil
    var expectedSalaryMinText: String = ""
    var expectedSalaryMaxText: String = ""

    var allSkills: [String] {
        Array(selectedSkills).sorted() + customSkills.filter { !selectedSkills.contains($0) }
    }

    var allInterests: [String] {
        Array(selectedInterests).sorted() + customInterests.filter { !selectedInterests.contains($0) }
    }

    var allOrganisations: [String] {
        Array(selectedOrganisations).sorted() + customOrganisations.filter { !selectedOrganisations.contains($0) }
    }

    static func from(profile: UserProfile) -> ProfileDraft {
        var draft = ProfileDraft()
        draft.fullName = profile.fullName
        if let dob = profile.dateOfBirth {
            draft.includeDOB = true
            draft.dateOfBirth = dob
        } else {
            draft.includeDOB = false
        }
        draft.gender = profile.gender
        draft.state = profile.state
        draft.district = profile.district
        draft.domicileState = profile.domicileState
        draft.reservationCategory = profile.reservationCategory.isEmpty ? "Not specified" : profile.reservationCategory
        draft.highestQualification = profile.highestQualification

        if let edu = profile.primaryEducation {
            draft.highestQualification = edu.level
            draft.degreeName = edu.degreeName
            draft.branchOrSubject = edu.branchOrSubject
            draft.institution = edu.institution
            draft.graduationStatus = edu.graduationStatus
            draft.currentYearOrSemester = edu.currentYearOrSemester
            if let m = edu.expectedGraduationMonth { draft.expectedGraduationMonth = m }
            if let y = edu.expectedGraduationYear { draft.expectedGraduationYear = y }
            if let m = edu.completionMonth { draft.completionMonth = m }
            if let y = edu.completionYear { draft.completionYear = y }
            draft.percentageOrCGPA = edu.percentageOrCGPA
        }

        draft.selectedSkills = Set(profile.skills.filter { !$0.isCustom }.map(\.name))
        draft.customSkills = profile.skills.filter(\.isCustom).map(\.name)
        draft.selectedInterests = Set(profile.interests.filter { !$0.isCustom }.map(\.name))
        draft.customInterests = profile.interests.filter(\.isCustom).map(\.name)
        draft.selectedPrimarySectors = Set(profile.primarySectorPreferences)
        draft.selectedSecondarySectors = Set(profile.secondarySectorPreferences)
        draft.selectedOrganisations = Set(profile.preferredOrganisations.filter { IndianRegionsData.defaultOrganisations.contains($0) })
        draft.customOrganisations = profile.preferredOrganisations.filter { !IndianRegionsData.defaultOrganisations.contains($0) }
        draft.selectedJobDomains = Set(profile.preferredJobDomains)
        draft.roleFocus = profile.roleFocus
        draft.employmentType = profile.employmentType
        draft.sectorPreference = profile.sectorPreference
        draft.preferredStates = Set(profile.preferredStates)
        draft.willingToRelocate = profile.willingToRelocate
        draft.preferredMinQualification = profile.preferredMinQualification
        if let minS = profile.expectedSalaryMinAnnual { draft.expectedSalaryMinText = String(minS) }
        if let maxS = profile.expectedSalaryMaxAnnual { draft.expectedSalaryMaxText = String(maxS) }
        return draft
    }
}

enum OnboardingStep: Int, CaseIterable, Identifiable {
    case basic = 0
    case education = 1
    case skillsInterests = 2
    case opportunities = 3
    case jobPreferences = 4
    case review = 5

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .basic: "About You"
        case .education: "Education"
        case .skillsInterests: "Skills & Interests"
        case .opportunities: "Opportunities"
        case .jobPreferences: "Job Preferences"
        case .review: "Review & Finish"
        }
    }

    var subtitle: String {
        switch self {
        case .basic: "Used only on your device to check age and state eligibility."
        case .education: "Tell us your qualification and current graduation status."
        case .skillsInterests: "Pick strengths separately from career areas you enjoy."
        case .opportunities: "Choose government, competitive exams, and corporate tracks."
        case .jobPreferences: "Optional filters — leave blank to keep exploring broadly."
        case .review: "Double-check your profile. You can update anything anytime."
        }
    }

    var systemImage: String {
        switch self {
        case .basic: "person.fill"
        case .education: "graduationcap.fill"
        case .skillsInterests: "sparkles"
        case .opportunities: "building.columns.fill"
        case .jobPreferences: "slider.horizontal.3"
        case .review: "checkmark.seal.fill"
        }
    }
}

struct OnboardingFlowView: View {
    let existingProfile: UserProfile?
    let onFinish: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var currentStep: OnboardingStep = .basic
    @State private var draft = ProfileDraft()
    @State private var showWelcome = true
    @State private var stepTrigger = 0

    var body: some View {
        ZStack {
            AppPalette.groupedBackground.ignoresSafeArea()

            if showWelcome {
                WelcomeSplashStep {
                    withAnimation(AppAnimation.gentle) {
                        showWelcome = false
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .leading)))
            } else {
                VStack(spacing: 0) {
                    headerProgress
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.top, 12)
                        .padding(.bottom, 8)

                    ScrollView {
                        VStack(alignment: .leading, spacing: AppSpacing.lg) {
                            stepTitleBanner
                            stepBody
                                .id(currentStep)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .trailing).combined(with: .opacity),
                                    removal: .move(edge: .leading).combined(with: .opacity)
                                ))
                        }
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.top, 8)
                        .padding(.bottom, 108)
                    }
                    .scrollDismissesKeyboard(.interactively)

                    bottomNavigationBar
                }
                .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: stepTrigger)
        .onAppear {
            if let existingProfile {
                draft = ProfileDraft.from(profile: existingProfile)
            }
        }
    }

    private var headerProgress: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Step \(currentStep.rawValue + 1) of \(OnboardingStep.allCases.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppPalette.primary)
                Spacer()
                if currentStep != .review {
                    Button("Skip to Review") {
                        withAnimation(AppAnimation.snappy) {
                            currentStep = .review
                            stepTrigger += 1
                        }
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 6) {
                ForEach(OnboardingStep.allCases) { step in
                    Capsule(style: .continuous)
                        .fill(step.rawValue <= currentStep.rawValue ? AppPalette.primary : AppPalette.primary.opacity(0.16))
                        .frame(height: 5)
                        .animation(AppAnimation.snappy, value: currentStep)
                }
            }
        }
    }

    private var stepTitleBanner: some View {
        HStack(spacing: 12) {
            RoundedIconBadge(systemImage: currentStep.systemImage, tint: AppPalette.primary, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(currentStep.title)
                    .font(.title2.weight(.bold))
                Text(currentStep.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private var stepBody: some View {
        switch currentStep {
        case .basic:
            OnboardingBasicStep(draft: $draft)
        case .education:
            OnboardingEducationStep(draft: $draft)
        case .skillsInterests:
            OnboardingSkillsInterestsStep(draft: $draft)
        case .opportunities:
            OnboardingPreferencesStep(draft: $draft, mode: .opportunities)
        case .jobPreferences:
            OnboardingPreferencesStep(draft: $draft, mode: .jobPreferences)
        case .review:
            OnboardingReviewStep(draft: draft) { step in
                withAnimation(AppAnimation.snappy) {
                    currentStep = step
                    stepTrigger += 1
                }
            }
        }
    }

    private var bottomNavigationBar: some View {
        HStack(spacing: 12) {
            if currentStep != .basic {
                Button {
                    withAnimation(AppAnimation.snappy) {
                        if let prev = OnboardingStep(rawValue: currentStep.rawValue - 1) {
                            currentStep = prev
                            stepTrigger += 1
                        }
                    }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .frame(width: 52, height: 52)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(AppPalette.cardBackground)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(AppPalette.subtleSeparator, lineWidth: 0.8)
                        )
                }
                .buttonStyle(PressableScaleButtonStyle())
                .accessibilityLabel("Previous step")
            }

            Button {
                if currentStep == .review {
                    saveProfileAndFinish()
                } else {
                    withAnimation(AppAnimation.snappy) {
                        if let next = OnboardingStep(rawValue: currentStep.rawValue + 1) {
                            currentStep = next
                            stepTrigger += 1
                        }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Text(currentStep == .review ? "Save & Start Exploring" : "Continue")
                    Image(systemName: currentStep == .review ? "checkmark.circle.fill" : "arrow.right")
                }
            }
            .buttonStyle(PrimaryCTAButtonStyle())
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
    }

    private func saveProfileAndFinish() {
        let profile = existingProfile ?? UserProfile()
        profile.fullName = draft.fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.dateOfBirth = draft.includeDOB ? draft.dateOfBirth : nil
        profile.gender = draft.gender
        profile.state = draft.state
        profile.district = draft.district.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.domicileState = draft.domicileState.isEmpty ? draft.state : draft.domicileState
        profile.reservationCategory = draft.reservationCategory == "Not specified" ? "" : draft.reservationCategory
        profile.highestQualification = draft.highestQualification
        profile.primarySectorPreferences = Array(draft.selectedPrimarySectors).sorted()
        profile.secondarySectorPreferences = Array(draft.selectedSecondarySectors).sorted()
        profile.preferredOrganisations = draft.allOrganisations
        profile.preferredJobDomains = Array(draft.selectedJobDomains).sorted()
        profile.roleFocus = draft.roleFocus
        profile.employmentType = draft.employmentType
        profile.sectorPreference = draft.sectorPreference
        profile.preferredStates = Array(draft.preferredStates).sorted()
        profile.willingToRelocate = draft.willingToRelocate
        profile.preferredMinQualification = draft.preferredMinQualification
        profile.expectedSalaryMinAnnual = Int(draft.expectedSalaryMinText.filter(\.isNumber))
        profile.expectedSalaryMaxAnnual = Int(draft.expectedSalaryMaxText.filter(\.isNumber))
        profile.hasCompletedOnboarding = true
        profile.updatedAt = Date()

        if existingProfile == nil {
            modelContext.insert(profile)
        }

        // Update primary education record
        if let edu = profile.primaryEducation {
            applyEducation(draft, to: edu)
        } else {
            let edu = EducationRecord(isPrimary: true)
            applyEducation(draft, to: edu)
            edu.profile = profile
            modelContext.insert(edu)
        }

        // Sync skills safely without mutating the relationship array while iterating
        let existingSkills = Array(profile.skills)
        profile.skills.removeAll()
        for old in existingSkills { modelContext.delete(old) }
        for skillName in draft.selectedSkills.sorted() {
            let item = Skill(name: skillName, isCustom: false)
            item.profile = profile
            modelContext.insert(item)
        }
        for custom in draft.customSkills where !draft.selectedSkills.contains(custom) {
            let item = Skill(name: custom, isCustom: true)
            item.profile = profile
            modelContext.insert(item)
        }

        // Sync interests safely without mutating the relationship array while iterating
        let existingInterests = Array(profile.interests)
        profile.interests.removeAll()
        for old in existingInterests { modelContext.delete(old) }
        for interestName in draft.selectedInterests.sorted() {
            let item = Interest(name: interestName, isCustom: false)
            item.profile = profile
            modelContext.insert(item)
        }
        for custom in draft.customInterests where !draft.selectedInterests.contains(custom) {
            let item = Interest(name: custom, isCustom: true)
            item.profile = profile
            modelContext.insert(item)
        }

        try? modelContext.save()
        PersistenceController.recalculateAllEligibility(context: modelContext, profile: profile)
        onFinish()
    }

    private func applyEducation(_ draft: ProfileDraft, to record: EducationRecord) {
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
    }
}

private struct WelcomeSplashStep: View {
    let onStart: () -> Void
    @State private var animateIcon = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            ZStack {
                Circle()
                    .fill(AppPalette.primary.opacity(0.11))
                    .frame(width: 120, height: 120)
                    .scaleEffect(animateIcon ? 1.06 : 0.94)
                    .animation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true), value: animateIcon)

                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 52, weight: .semibold))
                    .foregroundStyle(AppPalette.primary)
                    .symbolEffect(.bounce, value: animateIcon)
            }

            VStack(spacing: 10) {
                Text("ExamAlert")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                Text("Opportunities that match your future.")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            VStack(alignment: .leading, spacing: 14) {
                featureRow(icon: "person.text.rectangle.fill", tint: AppPalette.government, title: "Create your profile once", subtitle: "Match age, qualification, skills, and interests privately on your iPhone.")
                featureRow(icon: "building.columns.fill", tint: AppPalette.exam, title: "Clear opportunity categories", subtitle: "Separate government jobs, competitive exams, and corporate assessments.")
                featureRow(icon: "alarm.fill", tint: AppPalette.corporate, title: "Never miss a deadline", subtitle: "Track applications, view calendars, and get smart local reminders.")
            }
            .surfaceCard()

            Text("No account, Aadhaar, PAN, or passwords needed. Your profile stays local on your device.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)

            Spacer()

            Button(action: onStart) {
                HStack(spacing: 8) {
                    Text("Set Up My Profile")
                    Image(systemName: "arrow.right")
                }
            }
            .buttonStyle(PrimaryCTAButtonStyle())
            .padding(.bottom, 16)
        }
        .padding(.horizontal, AppSpacing.lg)
        .onAppear { animateIcon = true }
    }

    private func featureRow(icon: String, tint: Color, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedIconBadge(systemImage: icon, tint: tint, size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
