//
//  TripDay.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import Foundation
import CoreLocation

struct TripDay: Identifiable, Codable, Hashable {
    var id: UUID
    var tripID: UUID
    var date: Date
    var title: String
    var activities: [Activity]
    var notes: String

    init(
        id: UUID = UUID(),
        tripID: UUID,
        date: Date,
        title: String = "",
        activities: [Activity] = [],
        notes: String = ""
    ) {
        self.id = id
        self.tripID = tripID
        self.date = date
        self.title = title
        self.activities = activities
        self.notes = notes
    }

    var totalDayBudget: Double {
        activities.reduce(0) { $0 + $1.cost }
    }

    var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMM"
        return formatter.string(from: date)
    }
}
