//
//  TripDetailViewModel.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import Foundation
import SwiftUI
import Combine
import PDFKit

@MainActor
class TripDetailViewModel: ObservableObject {
    @Published var trip: Trip
    @Published var isEditing = false
    @Published var showingExportSheet = false
    @Published var pdfURL: URL?
    @Published var errorMessage: String?

    private let cloudKitManager: CloudKitManager
    private let pdfService: PDFExportService
    var onTripUpdated: ((Trip) -> Void)?

    init(
        trip: Trip,
        cloudKitManager: CloudKitManager = .shared,
        pdfService: PDFExportService = .shared
    ) {
        self.trip = trip
        self.cloudKitManager = cloudKitManager
        self.pdfService = pdfService
    }

    func addDay() {
        let lastDate = trip.days.last?.date ?? trip.startDate
        let newDate = Calendar.current.date(byAdding: .day, value: 1, to: lastDate) ?? Date()

        let newDay = TripDay(
            tripID: trip.id,
            date: newDate,
            title: "Día \(trip.days.count + 1)"
        )

        trip.days.append(newDay)
        trip.updatedAt = Date()
    }

    func deleteDay(at indexSet: IndexSet) {
        trip.days.remove(atOffsets: indexSet)
        trip.updatedAt = Date()
    }

    func addActivity(to day: TripDay) {
        guard let dayIndex = trip.days.firstIndex(where: { $0.id == day.id }) else { return }

        let newActivity = Activity(
            dayID: day.id,
            name: "Nueva actividad",
            startTime: day.date
        )

        trip.days[dayIndex].activities.append(newActivity)
        trip.updatedAt = Date()
    }

    func updateActivity(_ activity: Activity, in day: TripDay) {
        guard let dayIndex = trip.days.firstIndex(where: { $0.id == day.id }),
              let activityIndex = trip.days[dayIndex].activities.firstIndex(where: { $0.id == activity.id }) else {
            return
        }

        trip.days[dayIndex].activities[activityIndex] = activity
        trip.updatedAt = Date()
        updateBudget()
    }

    func deleteActivity(_ activity: Activity, from day: TripDay) {
        guard let dayIndex = trip.days.firstIndex(where: { $0.id == day.id }) else { return }

        trip.days[dayIndex].activities.removeAll { $0.id == activity.id }
        trip.updatedAt = Date()
        updateBudget()
    }

    func toggleActivityCompletion(_ activity: Activity, in day: TripDay) {
        guard let dayIndex = trip.days.firstIndex(where: { $0.id == day.id }),
              let activityIndex = trip.days[dayIndex].activities.firstIndex(where: { $0.id == activity.id }) else {
            return
        }

        trip.days[dayIndex].activities[activityIndex].isCompleted.toggle()
        trip.updatedAt = Date()
    }

    func updateBudget() {
        var totalSpent: Double = 0
        for day in trip.days {
            for activity in day.activities {
                totalSpent += activity.cost
            }
        }
        trip.spentBudget = totalSpent
    }

    func saveTrip() async {
        do {
            let updatedTrip = try await cloudKitManager.saveTrip(trip)
            self.trip = updatedTrip
            onTripUpdated?(updatedTrip)
        } catch {
            errorMessage = "Error saving: \(error.localizedDescription)"
        }
    }

    func exportToPDF() {
        if let url = pdfService.generateItineraryPDF(for: trip) {
            self.pdfURL = url
            self.showingExportSheet = true
        } else {
            errorMessage = "Error generating PDF"
        }
    }

    func getBudgetColor() -> Color {
        let percentage = trip.budgetPercentage
        if percentage < 50 {
            return .green
        } else if percentage < 80 {
            return .orange
        } else {
            return .red
        }
    }

    func getProgressValue() -> Double {
        let total = trip.days.reduce(0) { $0 + $1.activities.count }
        let completed = trip.days.reduce(0) { sum, day in
            sum + day.activities.filter { $0.isCompleted }.count
        }
        guard total > 0 else { return 0 }
        return Double(completed) / Double(total)
    }
}
