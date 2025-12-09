//
//  DayDetailView.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import SwiftUI
import MapKit

struct DayDetailView: View {
    let day: TripDay
    @ObservedObject var viewModel: TripDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingAddActivity = false
    @State private var selectedActivity: Activity?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(day.dayNumber)
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Total del día: \(String(format: "$%.2f", day.totalDayBudget))")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 8)
                }

                Section("Activities") {
                    if day.activities.isEmpty {
                        ContentUnavailableView(
                            "No activities",
                            systemImage: "calendar.badge.plus",
                            description: Text("Add activities for this day")
                        )
                    } else {
                        ForEach(day.activities.sorted(by: { $0.startTime < $1.startTime })) { activity in
                            ActivityRow(activity: activity, day: day, viewModel: viewModel)
                                .onTapGesture {
                                    selectedActivity = activity
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        viewModel.deleteActivity(activity, from: day)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                }

                if !day.notes.isEmpty {
                    Section("Notes") {
                        Text(day.notes)
                    }
                }
            }
            .navigationTitle("Day Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddActivity = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddActivity) {
                AddActivityView(day: day, viewModel: viewModel)
            }
            .sheet(item: $selectedActivity) { activity in
                EditActivityView(activity: activity, day: day, viewModel: viewModel)
            }
        }
    }
}

struct ActivityRow: View {
    let activity: Activity
    let day: TripDay
    @ObservedObject var viewModel: TripDetailViewModel

    var body: some View {
        HStack(spacing: 12) {
            Button {
                viewModel.toggleActivityCompletion(activity, in: day)
            } label: {
                Image(systemName: activity.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(activity.isCompleted ? .green : .gray)
                    .font(.title2)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Image(systemName: activity.category.icon)
                        .foregroundColor(.blue)

                    Text(activity.name)
                        .font(.headline)
                        .strikethrough(activity.isCompleted)
                }

                Text(activity.timeRange)
                    .font(.caption)
                    .foregroundColor(.secondary)

                if !activity.location.isEmpty {
                    HStack {
                        Image(systemName: "location.fill")
                            .font(.caption2)
                        Text(activity.location)
                            .font(.caption)
                    }
                    .foregroundColor(.secondary)
                }

                if activity.cost > 0 {
                    Text(String(format: "$%.2f", activity.cost))
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    DayDetailView(
        day: TripDay(
            tripID: UUID(),
            date: Date(),
            title: "Día de exploración"
        ),
        viewModel: TripDetailViewModel(trip: Trip(name: "Test", destination: "Test"))
    )
}
