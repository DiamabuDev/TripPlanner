//
//  AddDayView.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import SwiftUI

struct AddDayView: View {
    let trip: Trip
    @ObservedObject var viewModel: TripDetailViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var date: Date
    @State private var title: String = ""
    @State private var location: String = ""
    @State private var notes: String = ""
    @State private var activities: [ActivityInput] = []
    @State private var showingAddActivity = false

    init(trip: Trip, viewModel: TripDetailViewModel) {
        self.trip = trip
        self.viewModel = viewModel

        // Default date to the next day after the last day, or trip start date
        let lastDate = trip.days.last?.date ?? trip.startDate
        _date = State(initialValue: Calendar.current.date(byAdding: .day, value: 1, to: lastDate) ?? Date())
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Day Information") {
                    DatePicker("Date", selection: $date, in: trip.startDate...trip.endDate, displayedComponents: .date)

                    TextField("Title (optional)", text: $title)

                    TextField("Location (defaults to \(trip.destination))", text: $location)
                        .textContentType(.location)
                }

                Section {
                    Text("Location will default to the trip destination if left empty")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Section("Activities") {
                    if activities.isEmpty {
                        HStack {
                            Text("No activities yet")
                                .foregroundColor(.secondary)
                            Spacer()
                            Button {
                                showingAddActivity = true
                            } label: {
                                Label("Add Activity", systemImage: "plus.circle.fill")
                                    .font(.subheadline)
                            }
                        }
                    } else {
                        ForEach(activities.indices, id: \.self) { index in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(activities[index].name)
                                        .font(.subheadline)
                                    Text(activities[index].category.rawValue)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    if !activities[index].location.isEmpty {
                                        Text(activities[index].location)
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                    }
                                }

                                Spacer()

                                if activities[index].cost > 0 {
                                    Text(String(format: "$%.2f", activities[index].cost))
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                }
                            }
                        }
                        .onDelete { indexSet in
                            activities.remove(atOffsets: indexSet)
                        }

                        Button {
                            showingAddActivity = true
                        } label: {
                            Label("Add Another Activity", systemImage: "plus.circle")
                        }
                    }
                }

                Section("Notes (optional)") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle("Add Day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveDay()
                    }
                }
            }
            .sheet(isPresented: $showingAddActivity) {
                QuickAddActivityView(
                    defaultLocation: location.isEmpty ? trip.destination : location,
                    onSave: { activityInput in
                        activities.append(activityInput)
                    }
                )
            }
        }
    }

    private func saveDay() {
        let dayID = UUID()

        // Create activities from inputs
        let dayActivities = activities.map { input in
            Activity(
                dayID: dayID,
                name: input.name,
                description: input.description,
                startTime: input.startTime,
                endTime: input.endTime,
                location: input.location,
                category: input.category,
                cost: input.cost,
                notes: input.notes
            )
        }

        let newDay = TripDay(
            id: dayID,
            tripID: trip.id,
            date: date,
            title: title.isEmpty ? "Day \(viewModel.trip.days.count + 1)" : title,
            activities: dayActivities,
            notes: notes
        )

        viewModel.trip.days.append(newDay)
        viewModel.trip.updatedAt = Date()
        viewModel.updateBudget()

        dismiss()
    }
}

// Simplified activity input struct
struct ActivityInput: Identifiable {
    let id = UUID()
    var name: String
    var description: String = ""
    var startTime: Date
    var endTime: Date
    var location: String
    var category: ActivityCategory
    var cost: Double
    var notes: String = ""
}

struct QuickAddActivityView: View {
    let defaultLocation: String
    let onSave: (ActivityInput) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String = ""
    @State private var startTime = Date()
    @State private var endTime = Date().addingTimeInterval(3600)
    @State private var location: String = ""
    @State private var category: ActivityCategory = .activity
    @State private var cost: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Activity Details") {
                    TextField("Activity name", text: $name)

                    Picker("Category", selection: $category) {
                        ForEach(ActivityCategory.allCases, id: \.self) { cat in
                            HStack {
                                Image(systemName: cat.icon)
                                Text(cat.rawValue)
                            }
                            .tag(cat)
                        }
                    }
                }

                Section("Time") {
                    DatePicker("Start", selection: $startTime, displayedComponents: .hourAndMinute)
                    DatePicker("End", selection: $endTime, in: startTime..., displayedComponents: .hourAndMinute)
                }

                Section("Location") {
                    TextField("Location (defaults to \(defaultLocation))", text: $location)
                }

                Section("Cost (optional)") {
                    TextField("Cost", text: $cost)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Add Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let input = ActivityInput(
                            name: name,
                            startTime: startTime,
                            endTime: endTime,
                            location: location.isEmpty ? defaultLocation : location,
                            category: category,
                            cost: Double(cost) ?? 0
                        )
                        onSave(input)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

#Preview {
    AddDayView(
        trip: Trip(name: "Paris Trip", destination: "Paris, France"),
        viewModel: TripDetailViewModel(trip: Trip(name: "Paris Trip", destination: "Paris, France"))
    )
}
