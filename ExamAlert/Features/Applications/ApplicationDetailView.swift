import SwiftUI
import SwiftData

struct ApplicationDetailView: View {
    @Bindable var record: ApplicationRecord
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var showDeleteConfirm = false
    @State private var hasApplicationDate = false
    @State private var hasExaminationDate = false

    var body: some View {
        Form {
            Section("Opportunity") {
                VStack(alignment: .leading, spacing: 4) {
                    Text(record.opportunity?.title ?? "Tracked Application")
                        .font(.headline)
                    Text(record.opportunity?.organisation ?? "")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                if let oppURLString = record.opportunity?.officialApplicationURL, let url = URL(string: oppURLString) {
                    Link(destination: url) {
                        Label("Open Official Application Portal", systemImage: "arrow.up.right.square")
                    }
                }
            }

            Section("Current Status") {
                Picker("Status", selection: Binding(
                    get: { record.status },
                    set: { newStatus in
                        record.status = newStatus
                        record.updatedAt = Date()
                    }
                )) {
                    ForEach(ApplicationStatus.allCases) { status in
                        Label(status.rawValue, systemImage: status.systemImage).tag(status)
                    }
                }

                if record.status.requiresSubmissionConfirmation {
                    Toggle("I personally submitted on the official website", isOn: $record.userConfirmedSubmission)
                        .font(.subheadline)
                }
            }

            Section("Application Record") {
                TextField("Application / Registration Number", text: $record.applicationNumber)
                Toggle("Record Application Date", isOn: $hasApplicationDate)
                if hasApplicationDate {
                    DatePicker(
                        "Application Date",
                        selection: Binding(
                            get: { record.applicationDate ?? Date() },
                            set: { record.applicationDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                }
                Toggle("Payment Confirmed", isOn: $record.paymentConfirmed)
                if record.paymentConfirmed {
                    TextField("Payment Reference (optional)", text: $record.paymentReference)
                }
            }

            Section("Examination & Admit Card") {
                Toggle("Record Examination Date", isOn: $hasExaminationDate)
                if hasExaminationDate {
                    DatePicker(
                        "Examination Date",
                        selection: Binding(
                            get: { record.examinationDate ?? Date() },
                            set: { record.examinationDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                }
                TextField("Examination Centre", text: $record.examinationCentre)
                TextField("Venue Address", text: $record.venueAddress, axis: .vertical)
                    .lineLimit(2...4)
                TextField("Admit Card URL (optional)", text: $record.admitCardURL)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if let url = URL(string: record.admitCardURL), !record.admitCardURL.isEmpty {
                    Link(destination: url) {
                        Label("Open Admit Card Link", systemImage: "ticket.fill")
                    }
                }
            }

            Section("Progress & Notes") {
                TextField("Next Selection Stage", text: $record.nextSelectionStage)
                TextField("Personal notes, documents checklist, reminders…", text: $record.personalNotes, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section {
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("Remove from Application Tracker", systemImage: "trash")
                }
            }
        }
        .navigationTitle("Application Details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            hasApplicationDate = record.applicationDate != nil
            hasExaminationDate = record.examinationDate != nil
        }
        .onChange(of: hasApplicationDate) { _, enabled in
            record.applicationDate = enabled ? (record.applicationDate ?? Date()) : nil
            record.updatedAt = Date()
        }
        .onChange(of: hasExaminationDate) { _, enabled in
            record.examinationDate = enabled ? (record.examinationDate ?? Date()) : nil
            record.updatedAt = Date()
        }
        .onDisappear {
            record.updatedAt = Date()
            try? modelContext.save()
        }
        .confirmationDialog("Remove this tracked application?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Remove", role: .destructive) {
                modelContext.delete(record)
                try? modelContext.save()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}
