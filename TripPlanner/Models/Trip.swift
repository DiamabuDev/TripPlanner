//
//  Trip.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import Foundation
import CloudKit
import SwiftUI

struct Trip: Identifiable, Hashable {
    var id: UUID
    var name: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var days: [TripDay]
    var totalBudget: Double
    var spentBudget: Double
    var imageData: Data?
    var notes: String
    var recordID: CKRecord.ID?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String = "",
        destination: String = "",
        startDate: Date = Date(),
        endDate: Date = Date().addingTimeInterval(86400 * 7),
        days: [TripDay] = [],
        totalBudget: Double = 0,
        spentBudget: Double = 0,
        imageData: Data? = nil,
        notes: String = "",
        recordID: CKRecord.ID? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.destination = destination
        self.startDate = startDate
        self.endDate = endDate
        self.days = days
        self.totalBudget = totalBudget
        self.spentBudget = spentBudget
        self.imageData = imageData
        self.notes = notes
        self.recordID = recordID
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var durationInDays: Int {
        Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
    }

    var remainingBudget: Double {
        totalBudget - spentBudget
    }

    var budgetPercentage: Double {
        guard totalBudget > 0 else { return 0 }
        return (spentBudget / totalBudget) * 100
    }

    // CloudKit conversion
    func toCKRecord() -> CKRecord {
        let record = recordID != nil ? CKRecord(recordType: "Trip", recordID: recordID!) : CKRecord(recordType: "Trip")
        record["id"] = id.uuidString
        record["name"] = name
        record["destination"] = destination
        record["startDate"] = startDate
        record["endDate"] = endDate
        record["totalBudget"] = totalBudget
        record["spentBudget"] = spentBudget
        record["notes"] = notes
        record["createdAt"] = createdAt
        record["updatedAt"] = updatedAt

        if let imageData = imageData {
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try? imageData.write(to: tempURL)
            record["image"] = CKAsset(fileURL: tempURL)
        }

        return record
    }

    static func fromCKRecord(_ record: CKRecord) -> Trip? {
        guard let idString = record["id"] as? String,
              let id = UUID(uuidString: idString),
              let name = record["name"] as? String,
              let destination = record["destination"] as? String,
              let startDate = record["startDate"] as? Date,
              let endDate = record["endDate"] as? Date else {
            print("Failed to parse required Trip fields from CloudKit")
            return nil
        }

        var imageData: Data?
        if let asset = record["image"] as? CKAsset,
           let fileURL = asset.fileURL {
            imageData = try? Data(contentsOf: fileURL)
        }

        return Trip(
            id: id,
            name: name,
            destination: destination,
            startDate: startDate,
            endDate: endDate,
            totalBudget: record["totalBudget"] as? Double ?? 0,
            spentBudget: record["spentBudget"] as? Double ?? 0,
            imageData: imageData,
            notes: record["notes"] as? String ?? "",
            recordID: record.recordID,
            createdAt: record["createdAt"] as? Date ?? Date(),
            updatedAt: record["updatedAt"] as? Date ?? Date()
        )
    }
}
