//
//  LocalStorageManager.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import Foundation

class LocalStorageManager {
    static let shared = LocalStorageManager()

    private let tripsKey = "SavedTrips"
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    // Save trips to local storage
    func saveTrips(_ trips: [Trip]) {
        do {
            // Convert trips to a saveable format (without CloudKit IDs)
            let saveable = trips.map { trip -> [String: Any] in
                return [
                    "id": trip.id.uuidString,
                    "name": trip.name,
                    "destination": trip.destination,
                    "startDate": trip.startDate.timeIntervalSince1970,
                    "endDate": trip.endDate.timeIntervalSince1970,
                    "totalBudget": trip.totalBudget,
                    "spentBudget": trip.spentBudget,
                    "notes": trip.notes,
                    "imageData": trip.imageData?.base64EncodedString() ?? "",
                    "createdAt": trip.createdAt.timeIntervalSince1970,
                    "updatedAt": trip.updatedAt.timeIntervalSince1970,
                    "days": trip.days.map { day -> [String: Any] in
                        return [
                            "id": day.id.uuidString,
                            "tripID": day.tripID.uuidString,
                            "date": day.date.timeIntervalSince1970,
                            "title": day.title,
                            "notes": day.notes,
                            "activities": day.activities.map { activity -> [String: Any] in
                                return [
                                    "id": activity.id.uuidString,
                                    "dayID": activity.dayID.uuidString,
                                    "name": activity.name,
                                    "description": activity.description,
                                    "startTime": activity.startTime.timeIntervalSince1970,
                                    "endTime": activity.endTime.timeIntervalSince1970,
                                    "location": activity.location,
                                    "latitude": activity.latitude ?? 0,
                                    "longitude": activity.longitude ?? 0,
                                    "category": activity.category.rawValue,
                                    "cost": activity.cost,
                                    "isCompleted": activity.isCompleted,
                                    "notes": activity.notes
                                ]
                            }
                        ]
                    }
                ]
            }

            UserDefaults.standard.set(saveable, forKey: tripsKey)
            print("✅ Saved \(trips.count) trips to local storage")
        } catch {
            print("❌ Error saving trips: \(error)")
        }
    }

    // Load trips from local storage
    func loadTrips() -> [Trip] {
        guard let savedData = UserDefaults.standard.array(forKey: tripsKey) as? [[String: Any]] else {
            print("📱 No saved trips found")
            return []
        }

        let trips = savedData.compactMap { dict -> Trip? in
            guard let idString = dict["id"] as? String,
                  let id = UUID(uuidString: idString),
                  let name = dict["name"] as? String,
                  let destination = dict["destination"] as? String,
                  let startTimestamp = dict["startDate"] as? TimeInterval,
                  let endTimestamp = dict["endDate"] as? TimeInterval else {
                return nil
            }

            let imageString = dict["imageData"] as? String ?? ""
            let imageData = imageString.isEmpty ? nil : Data(base64Encoded: imageString)

            let daysData = dict["days"] as? [[String: Any]] ?? []
            let days = daysData.compactMap { dayDict -> TripDay? in
                guard let dayIDString = dayDict["id"] as? String,
                      let dayID = UUID(uuidString: dayIDString),
                      let tripIDString = dayDict["tripID"] as? String,
                      let tripID = UUID(uuidString: tripIDString),
                      let dateTimestamp = dayDict["date"] as? TimeInterval else {
                    return nil
                }

                let activitiesData = dayDict["activities"] as? [[String: Any]] ?? []
                let activities = activitiesData.compactMap { actDict -> Activity? in
                    guard let actIDString = actDict["id"] as? String,
                          let actID = UUID(uuidString: actIDString),
                          let actDayIDString = actDict["dayID"] as? String,
                          let actDayID = UUID(uuidString: actDayIDString),
                          let name = actDict["name"] as? String,
                          let startTimestamp = actDict["startTime"] as? TimeInterval,
                          let endTimestamp = actDict["endTime"] as? TimeInterval,
                          let categoryString = actDict["category"] as? String,
                          let category = ActivityCategory(rawValue: categoryString) else {
                        return nil
                    }

                    let lat = actDict["latitude"] as? Double
                    let lon = actDict["longitude"] as? Double

                    return Activity(
                        id: actID,
                        dayID: actDayID,
                        name: name,
                        description: actDict["description"] as? String ?? "",
                        startTime: Date(timeIntervalSince1970: startTimestamp),
                        endTime: Date(timeIntervalSince1970: endTimestamp),
                        location: actDict["location"] as? String ?? "",
                        latitude: lat == 0 ? nil : lat,
                        longitude: lon == 0 ? nil : lon,
                        category: category,
                        cost: actDict["cost"] as? Double ?? 0,
                        isCompleted: actDict["isCompleted"] as? Bool ?? false,
                        notes: actDict["notes"] as? String ?? ""
                    )
                }

                return TripDay(
                    id: dayID,
                    tripID: tripID,
                    date: Date(timeIntervalSince1970: dateTimestamp),
                    title: dayDict["title"] as? String ?? "",
                    activities: activities,
                    notes: dayDict["notes"] as? String ?? ""
                )
            }

            return Trip(
                id: id,
                name: name,
                destination: destination,
                startDate: Date(timeIntervalSince1970: startTimestamp),
                endDate: Date(timeIntervalSince1970: endTimestamp),
                days: days,
                totalBudget: dict["totalBudget"] as? Double ?? 0,
                spentBudget: dict["spentBudget"] as? Double ?? 0,
                imageData: imageData,
                notes: dict["notes"] as? String ?? "",
                createdAt: Date(timeIntervalSince1970: dict["createdAt"] as? TimeInterval ?? Date().timeIntervalSince1970),
                updatedAt: Date(timeIntervalSince1970: dict["updatedAt"] as? TimeInterval ?? Date().timeIntervalSince1970)
            )
        }

        print("✅ Loaded \(trips.count) trips from local storage")
        return trips
    }

    // Clear all trips
    func clearAllTrips() {
        UserDefaults.standard.removeObject(forKey: tripsKey)
        print("🗑️ Cleared all trips from local storage")
    }
}
