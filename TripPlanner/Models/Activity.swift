//
//  Activity.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import Foundation
import CoreLocation

struct Activity: Identifiable, Codable, Hashable {
    var id: UUID
    var dayID: UUID
    var name: String
    var description: String
    var startTime: Date
    var endTime: Date
    var location: String
    var latitude: Double?
    var longitude: Double?
    var category: ActivityCategory
    var cost: Double
    var isCompleted: Bool
    var notes: String

    init(
        id: UUID = UUID(),
        dayID: UUID,
        name: String = "",
        description: String = "",
        startTime: Date = Date(),
        endTime: Date = Date().addingTimeInterval(3600),
        location: String = "",
        latitude: Double? = nil,
        longitude: Double? = nil,
        category: ActivityCategory = .other,
        cost: Double = 0,
        isCompleted: Bool = false,
        notes: String = ""
    ) {
        self.id = id
        self.dayID = dayID
        self.name = name
        self.description = description
        self.startTime = startTime
        self.endTime = endTime
        self.location = location
        self.latitude = latitude
        self.longitude = longitude
        self.category = category
        self.cost = cost
        self.isCompleted = isCompleted
        self.notes = notes
    }

    var coordinate: CLLocationCoordinate2D? {
        guard let lat = latitude, let lon = longitude else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    var timeRange: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: startTime)) - \(formatter.string(from: endTime))"
    }

    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }
}

enum ActivityCategory: String, Codable, CaseIterable {
    case accommodation = "Accommodation"
    case food = "Food"
    case transport = "Transport"
    case activity = "Activity"
    case sightseeing = "Sightseeing"
    case shopping = "Shopping"
    case entertainment = "Entertainment"
    case other = "Other"

    var icon: String {
        switch self {
        case .accommodation: return "bed.double.fill"
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .activity: return "figure.walk"
        case .sightseeing: return "camera.fill"
        case .shopping: return "bag.fill"
        case .entertainment: return "ticket.fill"
        case .other: return "star.fill"
        }
    }

    var color: String {
        switch self {
        case .accommodation: return "blue"
        case .food: return "orange"
        case .transport: return "green"
        case .activity: return "purple"
        case .sightseeing: return "pink"
        case .shopping: return "yellow"
        case .entertainment: return "red"
        case .other: return "gray"
        }
    }
}
