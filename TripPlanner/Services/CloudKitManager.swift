//
//  CloudKitManager.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import Foundation
import CloudKit
import Combine

class CloudKitManager: ObservableObject {
    static let shared = CloudKitManager()

    private let container: CKContainer?
    private let privateDatabase: CKDatabase?
    private var isCloudKitAvailable = false

    @Published var isSyncing = false
    @Published var syncError: Error?

    private init() {
        // Disable CloudKit for now - app works in local-only mode
        // To enable: Add iCloud capability in Xcode (Signing & Capabilities)
        self.container = nil
        self.privateDatabase = nil
        self.isCloudKitAvailable = false
        print("📱 Running in local-only mode (CloudKit disabled)")
        print("💡 To enable CloudKit: Add iCloud capability in Xcode")

        // Uncomment below to enable CloudKit when entitlements are configured:
        /*
        let testContainer = CKContainer.default()
        self.container = testContainer
        self.privateDatabase = testContainer.privateCloudDatabase
        self.isCloudKitAvailable = true
        print("✅ CloudKit is available")
        */
    }

    // MARK: - Trip Operations

    func saveTrip(_ trip: Trip) async throws -> Trip {
        guard isCloudKitAvailable, let privateDatabase = privateDatabase else {
            print("📱 CloudKit not available, returning trip as-is")
            return trip // Return the trip without saving to CloudKit
        }

        isSyncing = true
        defer { isSyncing = false }

        let record = trip.toCKRecord()
        let savedRecord = try await privateDatabase.save(record)

        guard var updatedTrip = Trip.fromCKRecord(savedRecord) else {
            throw CloudKitError.conversionFailed
        }

        updatedTrip.days = trip.days
        return updatedTrip
    }

    func fetchTrips() async throws -> [Trip] {
        guard isCloudKitAvailable, let privateDatabase = privateDatabase else {
            print("📱 CloudKit not available, returning empty array")
            return [] // Return empty array if CloudKit isn't available
        }

        isSyncing = true
        defer { isSyncing = false }

        do {
            let query = CKQuery(recordType: "Trip", predicate: NSPredicate(value: true))
            query.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

            let results = try await privateDatabase.records(matching: query)
            let trips = results.matchResults.compactMap { _, result -> Trip? in
                guard case .success(let record) = result else { return nil }
                return Trip.fromCKRecord(record)
            }

            return trips
        } catch {
            // If CloudKit fails, return empty array instead of throwing
            print("CloudKit fetch failed: \(error.localizedDescription)")
            return []
        }
    }

    func deleteTrip(_ trip: Trip) async throws {
        guard isCloudKitAvailable, let privateDatabase = privateDatabase else {
            print("📱 CloudKit not available, skipping cloud deletion")
            return // Just return without error if CloudKit isn't available
        }

        guard let recordID = trip.recordID else { return }

        isSyncing = true
        defer { isSyncing = false }

        try await privateDatabase.deleteRecord(withID: recordID)
    }

    // MARK: - Account Status

    func checkAccountStatus() async -> CKAccountStatus {
        guard isCloudKitAvailable, let container = container else {
            return .noAccount
        }

        do {
            return try await container.accountStatus()
        } catch {
            return .couldNotDetermine
        }
    }

    func requestPermission() async -> Bool {
        guard isCloudKitAvailable, let container = container else {
            return false
        }

        do {
            let status = try await container.requestApplicationPermission(.userDiscoverability)
            return status == .granted
        } catch {
            return false
        }
    }
}

enum CloudKitError: Error {
    case conversionFailed
    case notAuthenticated
    case networkError

    var localizedDescription: String {
        switch self {
        case .conversionFailed:
            return "Failed to convert data"
        case .notAuthenticated:
            return "Could not authenticate with iCloud"
        case .networkError:
            return "Connection error"
        }
    }
}
