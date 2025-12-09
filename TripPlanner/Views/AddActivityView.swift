//
//  AddActivityView.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import SwiftUI
import MapKit

struct AddActivityView: View {
    let day: TripDay
    @ObservedObject var viewModel: TripDetailViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var description = ""
    @State private var startTime = Date()
    @State private var endTime = Date().addingTimeInterval(3600)
    @State private var location = ""
    @State private var category: ActivityCategory = .other
    @State private var cost = ""
    @State private var notes = ""
    @State private var searchText = ""
    @State private var selectedLocation: MKMapItem?

    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Activity name", text: $name)

                    Picker("Category", selection: $category) {
                        ForEach(ActivityCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }

                    TextEditor(text: $description)
                        .frame(minHeight: 60)
                }

                Section("Schedule") {
                    DatePicker("Start time", selection: $startTime, displayedComponents: .hourAndMinute)

                    DatePicker("End time", selection: $endTime, in: startTime..., displayedComponents: .hourAndMinute)
                }

                Section("Location") {
                    TextField("Search location", text: $searchText)
                        .onSubmit {
                            searchLocation()
                        }

                    TextField("Location", text: $location)
                }

                Section("Budget") {
                    TextField("Cost", text: $cost)
                        .keyboardType(.decimalPad)
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 60)
                }
            }
            .navigationTitle("New Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveActivity()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func searchLocation() {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchText

        let search = MKLocalSearch(request: request)
        search.start { response, error in
            guard let response = response, let item = response.mapItems.first else {
                return
            }

            selectedLocation = item
            location = item.name ?? searchText
        }
    }

    private func saveActivity() {
        let activity = Activity(
            dayID: day.id,
            name: name,
            description: description,
            startTime: startTime,
            endTime: endTime,
            location: location,
            latitude: selectedLocation?.placemark.coordinate.latitude,
            longitude: selectedLocation?.placemark.coordinate.longitude,
            category: category,
            cost: Double(cost) ?? 0,
            notes: notes
        )

        guard let dayIndex = viewModel.trip.days.firstIndex(where: { $0.id == day.id }) else { return }
        viewModel.trip.days[dayIndex].activities.append(activity)
        viewModel.updateBudget()

        dismiss()
    }
}

struct EditActivityView: View {
    @State var activity: Activity
    let day: TripDay
    @ObservedObject var viewModel: TripDetailViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Activity name", text: $activity.name)

                    Picker("Category", selection: $activity.category) {
                        ForEach(ActivityCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }

                    TextEditor(text: $activity.description)
                        .frame(minHeight: 60)
                }

                Section("Schedule") {
                    DatePicker("Start time", selection: $activity.startTime, displayedComponents: .hourAndMinute)

                    DatePicker("End time", selection: $activity.endTime, in: activity.startTime..., displayedComponents: .hourAndMinute)
                }

                Section("Location") {
                    TextField("Location", text: $activity.location)
                }

                Section("Budget") {
                    HStack {
                        Text("Cost")
                        TextField("0.00", value: $activity.cost, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section("Notes") {
                    TextEditor(text: $activity.notes)
                        .frame(minHeight: 60)
                }

                Section {
                    Toggle("Completed", isOn: $activity.isCompleted)
                }
            }
            .navigationTitle("Edit Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.updateActivity(activity, in: day)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AddActivityView(
        day: TripDay(tripID: UUID(), date: Date()),
        viewModel: TripDetailViewModel(trip: Trip(name: "Test", destination: "Test"))
    )
}
