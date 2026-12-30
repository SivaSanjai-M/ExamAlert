import Foundation
import SwiftData

@Model
final class ApplicationRecord {
    @Attribute(.unique) var id: UUID
    var statusRaw: String
    var applicationNumber: String
    var applicationDate: Date?
    var paymentConfirmed: Bool
    var paymentReference: String
    var examinationDate: Date?
    var examinationCentre: String
    var venueAddress: String
    var admitCardURL: String
    var nextSelectionStage: String
    var personalNotes: String
    var userConfirmedSubmission: Bool
    var createdAt: Date
    var updatedAt: Date

    var opportunity: Opportunity?

    init(
        id: UUID = UUID(),
        status: ApplicationStatus = .interested,
        applicationNumber: String = "",
        applicationDate: Date? = nil,
        paymentConfirmed: Bool = false,
        paymentReference: String = "",
        examinationDate: Date? = nil,
        examinationCentre: String = "",
        venueAddress: String = "",
        admitCardURL: String = "",
        nextSelectionStage: String = "",
        personalNotes: String = "",
        userConfirmedSubmission: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.statusRaw = status.rawValue
        self.applicationNumber = applicationNumber
        self.applicationDate = applicationDate
        self.paymentConfirmed = paymentConfirmed
        self.paymentReference = paymentReference
        self.examinationDate = examinationDate
        self.examinationCentre = examinationCentre
        self.venueAddress = venueAddress
        self.admitCardURL = admitCardURL
        self.nextSelectionStage = nextSelectionStage
        self.personalNotes = personalNotes
        self.userConfirmedSubmission = userConfirmedSubmission
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var status: ApplicationStatus {
        get { ApplicationStatus(rawValue: statusRaw) ?? .interested }
        set { statusRaw = newValue.rawValue }
    }
}
