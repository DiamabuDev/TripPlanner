//
//  TripListViewModel.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class TripListViewModel: ObservableObject {
    @Published var trips: [Trip] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""

    private let cloudKitManager: CloudKitManager
    private let localStorage: LocalStorageManager

    init(cloudKitManager: CloudKitManager = .shared, localStorage: LocalStorageManager = .shared) {
        self.cloudKitManager = cloudKitManager
        self.localStorage = localStorage

        // Load trips from local storage on init
        self.trips = localStorage.loadTrips()
    }

    var filteredTrips: [Trip] {
        if searchText.isEmpty {
            return trips
        }
        return trips.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.destination.localizedCaseInsensitiveContains(searchText)
        }
    }

    var upcomingTrips: [Trip] {
        trips.filter { $0.startDate > Date() }.sorted { $0.startDate < $1.startDate }
    }

    var pastTrips: [Trip] {
        trips.filter { $0.endDate < Date() }.sorted { $0.startDate > $1.startDate }
    }

    var currentTrips: [Trip] {
        let now = Date()
        return trips.filter { $0.startDate <= now && $0.endDate >= now }
    }

    func loadTrips() async {
        isLoading = true
        errorMessage = nil

        // Try to load from CloudKit if available
        do {
            let fetchedTrips = try await cloudKitManager.fetchTrips()
            if !fetchedTrips.isEmpty {
                trips = fetchedTrips
                localStorage.saveTrips(trips)
            } else {
                // If CloudKit is empty, use local storage
                trips = localStorage.loadTrips()
            }
        } catch {
            print("Error loading trips from CloudKit: \(error)")
            // Fall back to local storage
            trips = localStorage.loadTrips()
        }

        isLoading = false
    }

    func addTrip(_ trip: Trip) async {
        do {
            let savedTrip = try await cloudKitManager.saveTrip(trip)
            trips.append(savedTrip)
            trips.sort { $0.createdAt > $1.createdAt }
            localStorage.saveTrips(trips)
        } catch {
            errorMessage = "Error saving trip: \(error.localizedDescription)"
        }
    }

    func updateTrip(_ trip: Trip) async {
        do {
            let updatedTrip = try await cloudKitManager.saveTrip(trip)
            if let index = trips.firstIndex(where: { $0.id == updatedTrip.id }) {
                trips[index] = updatedTrip
            }
            localStorage.saveTrips(trips)
        } catch {
            errorMessage = "Error updating trip: \(error.localizedDescription)"
        }
    }

    func deleteTrip(_ trip: Trip) async {
        do {
            try await cloudKitManager.deleteTrip(trip)
            trips.removeAll { $0.id == trip.id }
            localStorage.saveTrips(trips)
        } catch {
            errorMessage = "Error deleting trip: \(error.localizedDescription)"
        }
    }

    func deleteTrip(at indexSet: IndexSet) async {
        for index in indexSet {
            guard index < filteredTrips.count else { continue }
            let trip = filteredTrips[index]
            await deleteTrip(trip)
        }
    }
}
