import SwiftUI
import SwiftData

struct ProfileView: View {
    @Bindable var profile: UserProfile
    @Environment(\.modelContext) private var modelContext

    @State private var activeEditor: ProfileEditorSheet?

    enum ProfileEditorSheet: String, Identifiable {
        case basic, education, skillsInterests, opportunities, jobPreferences
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.md) {
                    profileHeroCard

                    profileSectionCard(
                        title: "Basic Information",
                        icon: "person.fill",
                        tint: AppPalette.primary,
                        sheet: .basic
                    ) {
                        infoRow("Age", profile.calculatedAge.map { "\($0) years (auto-calculated)" } ?? "Add date of birth")
                        infoRow("Location", locationSummary)
                        if !profile.domicileState.isEmpty {
                            infoRow("Domicile", profile.domicileState)
                        }
                        if !profile.reservationCategory.isEmpty {
                            infoRow("Category", profile.reservationCategory)
                        }
                    }

                    profileSectionCard(
                        title: "Education & Qualifications",
                        icon: "graduationcap.fill",
                        tint: AppPalette.government,
                        sheet: .education
                    ) {
                        if let edu = profile.primaryEducation {
                            infoRow("Qualification", edu.formattedTitle)
                            infoRow("Status", edu.graduationStatus.rawValue)
                            if let timeline = edu.timelineLabel {
                                infoRow("Timeline", timeline)
                            }
                            if !edu.percentageOrCGPA.isEmpty {
                                infoRow("Score", edu.percentageOrCGPA)
                            }
                        } else {
                            infoRow("Highest", profile.highestQualification.rawValue)
                        }
                        if profile.educationRecords.count > 1 {
                            Text("+\(profile.educationRecords.count - 1) additional qualification(s)")
                                .font(.caption2)
                                .foregroundStyle(AppPalette.primary)
                        }
                    }

                    profileSectionCard(
                        title: "Skills & Interests",
                        icon: "sparkles",
                        tint: AppPalette.corporate,
                        sheet: .skillsInterests
                    ) {
                        if !profile.skills.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Skills")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                tagPreview(profile.skills.map(\.name), tint: AppPalette.primary)
                            }
                        } else {
                            infoRow("Skills", "None added yet")
                        }
                        if !profile.interests.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Interests")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                tagPreview(profile.interests.map(\.name), tint: AppPalette.corporate)
                            }
                        } else {
                            infoRow("Interests", "None added yet")
                        }
                    }

                    profileSectionCard(
                        title: "Preferred Opportunities",
                        icon: "building.columns.fill",
                        tint: AppPalette.exam,
                        sheet: .opportunities
                    ) {
                        let sectors = profile.primarySectorPreferences + profile.secondarySectorPreferences
                        infoRow("Categories", sectors.isEmpty ? "Open to all" : sectors.joined(separator: ", "))
                        infoRow("Organisations", profile.preferredOrganisations.isEmpty ? "Any organisation" : profile.preferredOrganisations.joined(separator: ", "))
                    }

                    profileSectionCard(
                        title: "Job Preferences",
                        icon: "slider.horizontal.3",
                        tint: .indigo,
                        sheet: .jobPreferences
                    ) {
                        infoRow("Domains", profile.preferredJobDomains.isEmpty ? "Any domain" : profile.preferredJobDomains.joined(separator: ", "))
                        infoRow("Role Focus", profile.roleFocus.rawValue)
                        infoRow("Employment", profile.employmentType.rawValue)
                        infoRow("Relocation", profile.willingToRelocate ? "Willing to relocate" : "Preferred states only")
                    }

                    NavigationLink {
                        SettingsView(profile: profile)
                    } label: {
                        HStack(spacing: 12) {
                            RoundedIconBadge(systemImage: "gearshape.fill", tint: .gray, size: 36)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Settings, Notifications & Privacy")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                Text("Manage reminders, official sources, and local data")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .surfaceCard()
                    }
                    .buttonStyle(PressableScaleButtonStyle())
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .background(AppPalette.groupedBackground)
            .navigationTitle("Profile")
            .sheet(item: $activeEditor) { sheet in
                ProfileEditorSheetContainer(profile: profile, section: sheet) {
                    profile.updatedAt = Date()
                    try? modelContext.save()
                    PersistenceController.recalculateAllEligibility(context: modelContext, profile: profile)
                }
            }
        }
    }

    private var profileHeroCard: some View {
        let pct = Int((profile.completenessFraction * 100).rounded())
        return HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppPalette.primary.opacity(0.14))
                    .frame(width: 58, height: 58)
                Text(initials)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppPalette.primary)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(profile.fullName.isEmpty ? "Your Profile" : profile.fullName)
                    .font(.title3.weight(.bold))
                Text(profile.primaryEducation?.formattedTitle ?? profile.highestQualification.rawValue)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("Updated \(DateFormatting.shortDate.string(from: profile.updatedAt))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(spacing: 4) {
                ProgressRingView(
                    fraction: profile.completenessFraction,
                    lineWidth: 5,
                    size: 46,
                    tint: AppPalette.primary,
                    centerLabel: "\(pct)%"
                )
                Text("Complete")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .surfaceCard()
    }

    private var initials: String {
        let parts = profile.fullName.split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first.map(String.init) }.joined()
        return letters.isEmpty ? "EA" : letters.uppercased()
    }

    private var locationSummary: String {
        let items = [profile.district, profile.state].filter { !$0.isEmpty }
        return items.isEmpty ? "Not specified" : items.joined(separator: ", ")
    }

    private func profileSectionCard<Content: View>(
        title: String,
        icon: String,
        tint: Color,
        sheet: ProfileEditorSheet,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(title, systemImage: icon)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(tint)
                Spacer()
                Button("Edit") {
                    activeEditor = sheet
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppPalette.primary)
            }
            Divider()
            VStack(alignment: .leading, spacing: 8) {
                content()
            }
        }
        .surfaceCard()
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 92, alignment: .leading)
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.primary)
            Spacer()
        }
    }

    private func tagPreview(_ items: [String], tint: Color) -> some View {
        FlowLayout(spacing: 6, lineSpacing: 6) {
            ForEach(items.prefix(10), id: \.self) { item in
                Text(item)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(tint)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(tint.opacity(0.11), in: Capsule(style: .continuous))
            }
            if items.count > 10 {
                Text("+\(items.count - 10) more")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(AppPalette.elevatedSurface, in: Capsule(style: .continuous))
            }
        }
    }
}
