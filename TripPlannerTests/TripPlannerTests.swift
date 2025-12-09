//
//  TripPlannerTests.swift
//  TripPlannerTests
//
//  Created by Diana Maldonado on 2025-12-09.
//

import Testing
import Foundation
import SwiftUI
import CoreLocation
@testable import TripPlanner

// MARK: - Trip Model Tests

struct TripModelTests {
    @Test func tripInitialization() {
        let trip = Trip(
            name: "Paris Trip",
            destination: "Paris, France",
            totalBudget: 3000
        )

        #expect(trip.name == "Paris Trip")
        #expect(trip.destination == "Paris, France")
        #expect(trip.totalBudget == 3000)
        #expect(trip.spentBudget == 0)
    }

    @Test func tripBudgetCalculations() {
        let trip = Trip(
            name: "Test",
            destination: "Test",
            totalBudget: 1000,
            spentBudget: 250
        )

        #expect(trip.remainingBudget == 750)
        #expect(trip.budgetPercentage == 25)
    }

    @Test func tripDurationCalculation() {
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .day, value: 7, to: startDate)!

        let trip = Trip(
            name: "Week Trip",
            destination: "Test",
            startDate: startDate,
            endDate: endDate
        )

        #expect(trip.durationInDays == 7)
    }

    @Test func tripWithNoBudgetReturnsZeroPercentage() {
        let trip = Trip(
            name: "Test",
            destination: "Test",
            totalBudget: 0,
            spentBudget: 100
        )

        #expect(trip.budgetPercentage == 0)
    }
}

// MARK: - Activity Model Tests

struct ActivityModelTests {
    @Test func activityInitialization() {
        let activity = Activity(
            dayID: UUID(),
            name: "Visit Eiffel Tower",
            category: .sightseeing,
            cost: 25.50
        )

        #expect(activity.name == "Visit Eiffel Tower")
        #expect(activity.category == .sightseeing)
        #expect(activity.cost == 25.50)
        #expect(activity.isCompleted == false)
    }

    @Test func activityWithCoordinates() {
        let activity = Activity(
            dayID: UUID(),
            name: "Eiffel Tower",
            latitude: 48.8584,
            longitude: 2.2945,
            category: .sightseeing
        )

        #expect(activity.coordinate != nil)
        #expect(activity.coordinate?.latitude == 48.8584)
        #expect(activity.coordinate?.longitude == 2.2945)
    }

    @Test func activityDurationCalculation() {
        let startTime = Date()
        let endTime = startTime.addingTimeInterval(3600) // 1 hour later

        let activity = Activity(
            dayID: UUID(),
            name: "Museum Visit",
            startTime: startTime,
            endTime: endTime,
            category: .sightseeing
        )

        #expect(activity.duration == 3600)
    }
}

// MARK: - TripDay Model Tests

struct TripDayModelTests {
    @Test func tripDayInitialization() {
        let tripID = UUID()
        let date = Date()

        let day = TripDay(
            tripID: tripID,
            date: date,
            title: "Day 1"
        )

        #expect(day.tripID == tripID)
        #expect(day.date == date)
        #expect(day.title == "Day 1")
        #expect(day.activities.isEmpty)
    }

    @Test func tripDayBudgetCalculation() {
        let day = TripDay(
            tripID: UUID(),
            date: Date(),
            activities: [
                Activity(dayID: UUID(), name: "Activity 1", cost: 50),
                Activity(dayID: UUID(), name: "Activity 2", cost: 75),
                Activity(dayID: UUID(), name: "Activity 3", cost: 25)
            ]
        )

        #expect(day.totalDayBudget == 150)
    }

    @Test func tripDayWithNoActivitiesHasZeroBudget() {
        let day = TripDay(
            tripID: UUID(),
            date: Date()
        )

        #expect(day.totalDayBudget == 0)
    }
}

// MARK: - Activity Category Tests

struct ActivityCategoryTests {
    @Test func allCategoriesHaveIcons() {
        for category in ActivityCategory.allCases {
            #expect(!category.icon.isEmpty)
        }
    }

    @Test func allCategoriesHaveColors() {
        for category in ActivityCategory.allCases {
            #expect(!category.color.isEmpty)
        }
    }

    @Test func categoryRawValues() {
        #expect(ActivityCategory.accommodation.rawValue == "Alojamiento")
        #expect(ActivityCategory.food.rawValue == "Comida")
        #expect(ActivityCategory.transport.rawValue == "Transporte")
    }
}

// MARK: - Document Model Tests

struct DocumentModelTests {
    @Test func documentInitialization() {
        let doc = TripDocument(
            tripID: UUID(),
            name: "Passport.pdf",
            documentType: .passport
        )

        #expect(doc.name == "Passport.pdf")
        #expect(doc.documentType == .passport)
    }

    @Test func documentFileSizeCalculation() {
        let data = Data(count: 1024) // 1KB
        let doc = TripDocument(
            tripID: UUID(),
            name: "test.pdf",
            fileData: data
        )

        #expect(doc.fileSize != nil)
    }
}

// MARK: - ViewModel Tests

@MainActor
struct TripListViewModelTests {
    @Test func viewModelInitialization() {
        let viewModel = TripListViewModel()

        #expect(viewModel.trips.isEmpty)
        #expect(viewModel.searchText.isEmpty)
        #expect(viewModel.isLoading == false)
    }

    @Test func filteredTripsWithEmptySearch() {
        let viewModel = TripListViewModel()
        viewModel.trips = [
            Trip(name: "Paris", destination: "France"),
            Trip(name: "Tokyo", destination: "Japan")
        ]

        #expect(viewModel.filteredTrips.count == 2)
    }

    @Test func filteredTripsWithSearch() {
        let viewModel = TripListViewModel()
        viewModel.trips = [
            Trip(name: "Paris", destination: "France"),
            Trip(name: "Tokyo", destination: "Japan")
        ]
        viewModel.searchText = "Paris"

        #expect(viewModel.filteredTrips.count == 1)
        #expect(viewModel.filteredTrips.first?.name == "Paris")
    }

    @Test func upcomingTripsFilter() {
        let viewModel = TripListViewModel()
        let futureDate = Calendar.current.date(byAdding: .day, value: 30, to: Date())!

        viewModel.trips = [
            Trip(name: "Future Trip", destination: "Test", startDate: futureDate),
            Trip(name: "Past Trip", destination: "Test", startDate: Date().addingTimeInterval(-86400 * 30))
        ]

        #expect(viewModel.upcomingTrips.count == 1)
        #expect(viewModel.upcomingTrips.first?.name == "Future Trip")
    }

    @Test func pastTripsFilter() {
        let viewModel = TripListViewModel()
        let pastDate = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
        let pastEndDate = Calendar.current.date(byAdding: .day, value: -25, to: Date())!

        viewModel.trips = [
            Trip(name: "Past Trip", destination: "Test", startDate: pastDate, endDate: pastEndDate),
            Trip(name: "Future Trip", destination: "Test", startDate: Date().addingTimeInterval(86400 * 30))
        ]

        #expect(viewModel.pastTrips.count == 1)
        #expect(viewModel.pastTrips.first?.name == "Past Trip")
    }
}

@MainActor
struct TripDetailViewModelTests {
    @Test func viewModelInitialization() {
        let trip = Trip(name: "Test Trip", destination: "Test")
        let viewModel = TripDetailViewModel(trip: trip)

        #expect(viewModel.trip.name == "Test Trip")
        #expect(viewModel.isEditing == false)
    }

    @Test func addDay() {
        let trip = Trip(name: "Test", destination: "Test")
        let viewModel = TripDetailViewModel(trip: trip)

        viewModel.addDay()

        #expect(viewModel.trip.days.count == 1)
    }

    @Test func updateBudget() {
        var trip = Trip(name: "Test", destination: "Test", totalBudget: 1000)
        let day = TripDay(
            tripID: trip.id,
            date: Date(),
            activities: [
                Activity(dayID: UUID(), name: "Activity", cost: 100)
            ]
        )
        trip.days = [day]

        let viewModel = TripDetailViewModel(trip: trip)
        viewModel.updateBudget()

        #expect(viewModel.trip.spentBudget == 100)
    }

    @Test func getBudgetColorGreen() {
        let trip = Trip(name: "Test", destination: "Test", totalBudget: 1000, spentBudget: 300)
        let viewModel = TripDetailViewModel(trip: trip)

        let color = viewModel.getBudgetColor()
        #expect(color == .green)
    }

    @Test func getBudgetColorOrange() {
        let trip = Trip(name: "Test", destination: "Test", totalBudget: 1000, spentBudget: 600)
        let viewModel = TripDetailViewModel(trip: trip)

        let color = viewModel.getBudgetColor()
        #expect(color == .orange)
    }

    @Test func getBudgetColorRed() {
        let trip = Trip(name: "Test", destination: "Test", totalBudget: 1000, spentBudget: 900)
        let viewModel = TripDetailViewModel(trip: trip)

        let color = viewModel.getBudgetColor()
        #expect(color == .red)
    }

    @Test func getProgressValue() {
        var trip = Trip(name: "Test", destination: "Test")
        let dayID = UUID()
        let day = TripDay(
            tripID: trip.id,
            date: Date(),
            activities: [
                Activity(dayID: dayID, name: "Activity 1", isCompleted: true),
                Activity(dayID: dayID, name: "Activity 2", isCompleted: false)
            ]
        )
        trip.days = [day]

        let viewModel = TripDetailViewModel(trip: trip)
        let progress = viewModel.getProgressValue()

        #expect(progress == 0.5)
    }

    @Test func getProgressValueWithNoActivities() {
        let trip = Trip(name: "Test", destination: "Test")
        let viewModel = TripDetailViewModel(trip: trip)

        let progress = viewModel.getProgressValue()
        #expect(progress == 0)
    }
}
