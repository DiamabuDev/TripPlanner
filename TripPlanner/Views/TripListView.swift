//
//  TripListView.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import SwiftUI

struct TripListView: View {
    @StateObject private var viewModel = TripListViewModel()
    @State private var showingAddTrip = false
    @State private var selectedTrip: Trip?

    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isLoading {
                    ProgressView("Loading trips...")
                } else if viewModel.trips.isEmpty {
                    emptyStateView
                } else {
                    tripListContent
                }
            }
            .navigationTitle("My Trips")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddTrip = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Search trips")
            .sheet(isPresented: $showingAddTrip) {
                AddEditTripView(viewModel: viewModel)
            }
            .sheet(item: $selectedTrip) { trip in
                TripDetailView(trip: trip)
            }
            .task {
                await viewModel.loadTrips()
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "airplane.departure")
                .font(.system(size: 80))
                .foregroundColor(.gray)

            Text("No trips planned")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Start planning your next adventure")
                .foregroundColor(.secondary)

            Button {
                showingAddTrip = true
            } label: {
                Label("Create Trip", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.top)
        }
        .padding()
    }

    private var tripListContent: some View {
        ScrollView {
            VStack(spacing: 24) {
                if !viewModel.currentTrips.isEmpty {
                    tripSection(title: "Current", trips: viewModel.currentTrips, color: .green)
                }

                if !viewModel.upcomingTrips.isEmpty {
                    tripSection(title: "Upcoming Trips", trips: viewModel.upcomingTrips, color: .blue)
                }

                if !viewModel.pastTrips.isEmpty {
                    tripSection(title: "Past Trips", trips: viewModel.pastTrips, color: .gray)
                }
            }
            .padding()
        }
    }

    private func tripSection(title: String, trips: [Trip], color: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)

            ForEach(trips) { trip in
                TripCard(trip: trip)
                    .onTapGesture {
                        selectedTrip = trip
                    }
                    .contextMenu {
                        Button(role: .destructive) {
                            Task {
                                await viewModel.deleteTrip(trip)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
    }
}

struct TripCard: View {
    let trip: Trip

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(trip.name)
                        .font(.headline)
                        .fontWeight(.bold)

                    HStack {
                        Image(systemName: "location.fill")
                            .font(.caption)
                        Text(trip.destination)
                            .font(.subheadline)
                    }
                    .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(trip.durationInDays) days")
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(8)

                    if trip.totalBudget > 0 {
                        Text(String(format: "$%.0f", trip.totalBudget))
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                }
            }

            Divider()

            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.blue)
                Text(trip.startDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)

                Spacer()

                Image(systemName: "calendar")
                    .foregroundColor(.blue)
                Text(trip.endDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
            }

            if trip.totalBudget > 0 {
                BudgetProgressBar(
                    spent: trip.spentBudget,
                    total: trip.totalBudget
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}

struct BudgetProgressBar: View {
    let spent: Double
    let total: Double

    private var percentage: Double {
        guard total > 0 else { return 0 }
        return min(spent / total, 1.0)
    }

    private var color: Color {
        if percentage < 0.5 {
            return .green
        } else if percentage < 0.8 {
            return .orange
        } else {
            return .red
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Budget")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                Text(String(format: "$%.0f / $%.0f", spent, total))
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(color)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))

                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geometry.size.width * percentage)
                }
            }
            .frame(height: 8)
        }
    }
}

#Preview {
    TripListView()
}
