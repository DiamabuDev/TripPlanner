//
//  TripDocument.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import Foundation
import CloudKit

struct TripDocument: Identifiable, Hashable {
    var id: UUID
    var tripID: UUID
    var name: String
    var documentType: DocumentType
    var fileData: Data?
    var fileURL: URL?
    var uploadDate: Date
    var recordID: CKRecord.ID?

    init(
        id: UUID = UUID(),
        tripID: UUID,
        name: String,
        documentType: DocumentType = .other,
        fileData: Data? = nil,
        fileURL: URL? = nil,
        uploadDate: Date = Date(),
        recordID: CKRecord.ID? = nil
    ) {
        self.id = id
        self.tripID = tripID
        self.name = name
        self.documentType = documentType
        self.fileData = fileData
        self.fileURL = fileURL
        self.uploadDate = uploadDate
        self.recordID = recordID
    }

    var fileSize: String? {
        guard let data = fileData else { return nil }
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(data.count))
    }
}

enum DocumentType: String, Codable, CaseIterable {
    case passport = "Passport"
    case ticket = "Ticket"
    case reservation = "Reservation"
    case insurance = "Insurance"
    case visa = "Visa"
    case other = "Other"

    var icon: String {
        switch self {
        case .passport: return "doc.text.fill"
        case .ticket: return "ticket.fill"
        case .reservation: return "calendar.badge.checkmark"
        case .insurance: return "shield.fill"
        case .visa: return "checkmark.seal.fill"
        case .other: return "doc.fill"
        }
    }
}
