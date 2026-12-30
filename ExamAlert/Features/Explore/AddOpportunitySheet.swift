import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct AddOpportunitySheet: View {
    let profile: UserProfile
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var title = ""
    @State private var organisation = ""
    @State private var category: OpportunityCategory = .governmentRecruitment
    @State private var kind: OpportunityKind = .examination
    @State private var sector: OpportunitySector = .centralGovernment
    @State private var summary = ""

    // Eligibility Criteria
    @State private var specifyQualification = false
    @State private var minQualification: QualificationLevel = .undergraduate
    @State private var allowsFinalYear: Bool = false
    @State private var specifyFinalYearPolicy = false
    @State private var minAgeText = ""
    @State private var maxAgeText = ""
    @State private var specifyAgeCutOff = false
    @State private var ageCutOffDate = Date()
    @State private var ageRelaxationNote = ""
    @State private var eligibleStatesText = ""

    // Important Dates
    @State private var includeStartDate = false
    @State private var startDate = Date()
    @State private var includeEndDate = true
    @State private var endDate = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
    @State private var includeExamDate = false
    @State private var examDate = Calendar.current.date(byAdding: .day, value: 45, to: Date()) ?? Date()

    // Details & Links
    @State private var vacancyDetails = ""
    @State private var applicationFee = ""
    @State private var salaryNote = ""
    @State private var notificationURL = ""
    @State private var applicationURL = ""
    @State private var attachedPDFPath: String?
    @State private var attachedPDFName: String?
    @State private var showPDFPicker = false
    @State private var quickPasteText = ""
    @State private var autoFillStatus: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Paste a notice message or summary here…", text: $quickPasteText, axis: .vertical)
                        .lineLimit(3...6)
                    HStack {
                        Button {
                            applyQuickPaste()
                        } label: {
                            Label("Auto-Fill Details", systemImage: "wand.and.stars")
                                .font(.subheadline.weight(.semibold))
                        }
                        .disabled(quickPasteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        Spacer()
                        if let autoFillStatus {
                            Text(autoFillStatus)
                                .font(.caption2)
                                .foregroundStyle(AppPalette.matchStrong)
                        }
                    }
                } header: {
                    Text("Quick Paste (Saves Typing)")
                } footer: {
                    Text("Paste any recruitment announcement text to auto-fill title, organisation, qualification, age limit, date, and official link offline.")
                }

                Section("Basic Details") {
                    TextField("Opportunity / Exam Name", text: $title)
                    TextField("Recruiting Organisation (e.g., UPSC, SSC)", text: $organisation)
                    Picker("Category", selection: $category) {
                        ForEach(OpportunityCategory.allCases) { item in
                            Text(item.shortName).tag(item)
                        }
                    }
                    Picker("Type", selection: $kind) {
                        ForEach(OpportunityKind.allCases) { item in
                            Text(item.displayName).tag(item)
                        }
                    }
                    Picker("Sector", selection: $sector) {
                        ForEach(OpportunitySector.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    TextField("Short summary (optional)", text: $summary, axis: .vertical)
                        .lineLimit(2...4)
                }

                Section("Published Eligibility Criteria") {
                    Toggle("Specify Minimum Qualification", isOn: $specifyQualification)
                    if specifyQualification {
                        Picker("Minimum Qualification", selection: $minQualification) {
                            ForEach(QualificationLevel.allCases) { level in
                                Text(level.rawValue).tag(level)
                            }
                        }
                    }
                    Toggle("Final-year Policy Stated?", isOn: $specifyFinalYearPolicy)
                    if specifyFinalYearPolicy {
                        Toggle("Final-year Students Allowed", isOn: $allowsFinalYear)
                    }
                    HStack {
                        TextField("Min Age", text: $minAgeText)
                            .keyboardType(.numberPad)
                        Divider()
                        TextField("Max Age", text: $maxAgeText)
                            .keyboardType(.numberPad)
                    }
                    Toggle("Specify Age Cut-off Date", isOn: $specifyAgeCutOff)
                    if specifyAgeCutOff {
                        DatePicker("Cut-off Date", selection: $ageCutOffDate, displayedComponents: .date)
                    }
                    TextField("Age relaxation note (optional)", text: $ageRelaxationNote)
                    TextField("Eligible states (comma-separated, e.g. Tamil Nadu)", text: $eligibleStatesText)
                }

                Section("Important Dates") {
                    Toggle("Application Start Date", isOn: $includeStartDate)
                    if includeStartDate {
                        DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                    }
                    Toggle("Application Closing Date", isOn: $includeEndDate)
                    if includeEndDate {
                        DatePicker("Closing Date", selection: $endDate, displayedComponents: .date)
                    }
                    Toggle("Examination Date", isOn: $includeExamDate)
                    if includeExamDate {
                        DatePicker("Exam Date", selection: $examDate, displayedComponents: .date)
                    }
                }

                Section("Notification & Official Links") {
                    TextField("Vacancy details (optional)", text: $vacancyDetails)
                    TextField("Application fee (optional)", text: $applicationFee)
                    TextField("Pay / Salary info (optional)", text: $salaryNote)
                    TextField("Official notification URL", text: $notificationURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("Official application URL", text: $applicationURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Button {
                        showPDFPicker = true
                    } label: {
                        Label(attachedPDFName ?? "Attach Official Notification PDF", systemImage: "doc.badge.plus")
                    }
                }
            }
            .navigationTitle("Add Notification")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveOpportunity()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || organisation.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .fileImporter(isPresented: $showPDFPicker, allowedContentTypes: [.pdf]) { result in
                if case .success(let url) = result {
                    copyPDFToAppDocuments(from: url)
                }
            }
        }
    }

    private func applyQuickPaste() {
        let extracted = QuickNoticeParser.extract(from: quickPasteText)
        var filled = 0
        if let t = extracted.title, title.isEmpty { title = t; filled += 1 }
        if let o = extracted.organisation, organisation.isEmpty { organisation = o; filled += 1 }
        if let q = extracted.minQualification {
            specifyQualification = true
            minQualification = q
            filled += 1
        }
        if let fy = extracted.allowsFinalYear {
            specifyFinalYearPolicy = true
            allowsFinalYear = fy
            filled += 1
        }
        if let low = extracted.minAge { minAgeText = String(low); filled += 1 }
        if let high = extracted.maxAge { maxAgeText = String(high); filled += 1 }
        if let d = extracted.closingDate {
            includeEndDate = true
            endDate = d
            filled += 1
        }
        if let u = extracted.url, notificationURL.isEmpty {
            notificationURL = u
            filled += 1
        }
        autoFillStatus = filled > 0 ? "Filled \(filled) field(s)" : "No clear fields found"
    }

    private func copyPDFToAppDocuments(from url: URL) {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let fileManager = FileManager.default
        guard let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let folder = docs.appendingPathComponent("Notifications", isDirectory: true)
        try? fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        let destination = folder.appendingPathComponent("\(UUID().uuidString)_\(url.lastPathComponent)")
        do {
            try fileManager.copyItem(at: url, to: destination)
            attachedPDFPath = destination.path
            attachedPDFName = url.lastPathComponent
        } catch {
            attachedPDFPath = nil
        }
    }

    private func saveOpportunity() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanOrg = organisation.trimmingCharacters(in: .whitespacesAndNewlines)
        let states = eligibleStatesText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let key = OpportunityImporter.externalKey(
            sourceKey: "manual",
            identifierOrURL: "\(cleanOrg)_\(cleanTitle)_\(Int(Date().timeIntervalSince1970))"
        )

        let opp = Opportunity(
            externalKey: key,
            title: cleanTitle,
            organisation: cleanOrg,
            category: category,
            kind: kind,
            sector: sector,
            summary: summary.trimmingCharacters(in: .whitespacesAndNewlines),
            requiredMinQualification: specifyQualification ? minQualification : nil,
            allowsFinalYear: specifyFinalYearPolicy ? allowsFinalYear : nil,
            minAge: Int(minAgeText.filter(\.isNumber)),
            maxAge: Int(maxAgeText.filter(\.isNumber)),
            ageCutOffDate: specifyAgeCutOff ? ageCutOffDate : nil,
            ageRelaxationNote: ageRelaxationNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : ageRelaxationNote.trimmingCharacters(in: .whitespacesAndNewlines),
            eligibleStates: states,
            vacancyDetails: vacancyDetails.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : vacancyDetails.trimmingCharacters(in: .whitespacesAndNewlines),
            applicationStartDate: includeStartDate ? startDate : nil,
            applicationEndDate: includeEndDate ? endDate : nil,
            examinationDate: includeExamDate ? examDate : nil,
            applicationFeeNote: applicationFee.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : applicationFee.trimmingCharacters(in: .whitespacesAndNewlines),
            salaryNote: salaryNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : salaryNote.trimmingCharacters(in: .whitespacesAndNewlines),
            officialNotificationURL: notificationURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notificationURL.trimmingCharacters(in: .whitespacesAndNewlines),
            localPDFPath: attachedPDFPath,
            officialApplicationURL: applicationURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : applicationURL.trimmingCharacters(in: .whitespacesAndNewlines),
            sourcePublicationDate: Date(),
            lastVerifiedDate: Date(),
            verificationStatus: .userAdded,
            isOfficialGovernmentSource: category != .corporateRecruitment
        )
        modelContext.insert(opp)

        let eval = EligibilityEngine.evaluate(profile: profile.makeSnapshot(), opportunity: opp.makeSnapshot())
        let assessment = EligibilityAssessment(
            status: eval.status,
            summary: eval.summary,
            reasons: eval.reasons,
            caveats: eval.caveats,
            manualVerificationItems: eval.manualVerificationItems,
            evaluatedProfileUpdatedAt: profile.updatedAt
        )
        assessment.opportunity = opp
        modelContext.insert(assessment)
        try? modelContext.save()
    }
}
