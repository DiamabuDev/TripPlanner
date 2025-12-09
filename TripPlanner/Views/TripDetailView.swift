//
//  TripDetailView.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import SwiftUI
import MapKit

struct TripDetailView: View {
    @ObservedObject var viewModel: TripDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingAddDay = false
    @State private var selectedDay: TripDay?
    @State private var showingMap = false
    @State private var showingAddDayForm = false

    init(trip: Trip) {
        self.viewModel = TripDetailViewModel(trip: trip)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection

                    budgetSection

                    progressSection

                    if viewModel.trip.days.isEmpty {
                        emptyDaysView
                    } else {
                        daysSection
                    }

                    actionButtons
                }
                .padding()
            }
            .navigationTitle(viewModel.trip.name)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            viewModel.exportToPDF()
                        } label: {
                            Label("Export PDF", systemImage: "doc.fill")
                        }

                        Button {
                            showingMap = true
                        } label: {
                            Label("View on Map", systemImage: "map.fill")
                        }

                        Button {
                            Task {
                                await viewModel.saveTrip()
                            }
                        } label: {
                            Label("Save", systemImage: "square.and.arrow.down")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(item: $selectedDay) { day in
                DayDetailView(day: day, viewModel: viewModel)
            }
            .sheet(isPresented: $showingMap) {
                TripMapView(trip: viewModel.trip)
            }
            .sheet(isPresented: $viewModel.showingExportSheet) {
                if let pdfURL = viewModel.pdfURL {
                    ShareSheet(items: [pdfURL])
                }
            }
            .sheet(isPresented: $showingAddDayForm) {
                AddDayView(trip: viewModel.trip, viewModel: viewModel)
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.blue)
                Text(viewModel.trip.destination)
                    .font(.title2)
                    .fontWeight(.semibold)
            }

            HStack {
                Label(
                    viewModel.trip.startDate.formatted(date: .abbreviated, time: .omitted),
                    systemImage: "calendar"
                )
                Text("-")
                Text(viewModel.trip.endDate.formatted(date: .abbreviated, time: .omitted))
            }
            .font(.subheadline)
            .foregroundColor(.secondary)

            if !viewModel.trip.notes.isEmpty {
                Text(viewModel.trip.notes)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var budgetSection: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Budget")
                    .font(.headline)
                Spacer()
                Text(String(format: "$%.2f", viewModel.trip.totalBudget))
                    .font(.title3)
                    .fontWeight(.bold)
            }

            BudgetProgressBar(
                spent: viewModel.trip.spentBudget,
                total: viewModel.trip.totalBudget
            )

            HStack {
                VStack(alignment: .leading) {
                    Text("Spent")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(String(format: "$%.2f", viewModel.trip.spentBudget))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("Remaining")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(String(format: "$%.2f", viewModel.trip.remainingBudget))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(viewModel.getBudgetColor())
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Trip Progress")
                    .font(.headline)
                Spacer()
                Text(String(format: "%.0f%%", viewModel.getProgressValue() * 100))
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }

            ProgressView(value: viewModel.getProgressValue())
                .tint(.blue)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var emptyDaysView: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 50))
                .foregroundColor(.gray)

            Text("No days planned")
                .font(.headline)
                .foregroundColor(.secondary)

            Button {
                showingAddDayForm = true
            } label: {
                Label("Add Day", systemImage: "plus.circle.fill")
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
        .padding(.vertical, 40)
    }

    private var daysSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Itinerary")
                    .font(.title2)
                    .fontWeight(.bold)

                Spacer()

                Button {
                    showingAddDayForm = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }

            ForEach(viewModel.trip.days.sorted(by: { $0.date < $1.date })) { day in
                DayCard(day: day, viewModel: viewModel)
                    .onTapGesture {
                        selectedDay = day
                    }
            }
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button {
                showingMap = true
            } label: {
                Label("View Map", systemImage: "map")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }

            Button {
                viewModel.exportToPDF()
            } label: {
                Label("Export", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
    }
}

struct DayCard: View {
    let day: TripDay
    @ObservedObject var viewModel: TripDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(day.dayNumber)
                        .font(.headline)
                        .fontWeight(.bold)

                    if !day.title.isEmpty {
                        Text(day.title)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("\(day.activities.count) activities")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if day.totalDayBudget > 0 {
                        Text(String(format: "$%.2f", day.totalDayBudget))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                }
            }

            if !day.activities.isEmpty {
                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(day.activities.prefix(3).sorted(by: { $0.startTime < $1.startTime })) { activity in
                        HStack {
                            Image(systemName: activity.category.icon)
                                .foregroundColor(.blue)
                                .frame(width: 20)

                            Text(activity.name)
                                .font(.subheadline)

                            Spacer()

                            Text(activity.timeRange.components(separatedBy: " - ").first ?? "")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }

                    if day.activities.count > 3 {
                        Text("+\(day.activities.count - 3) more")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    TripDetailView(trip: Trip(
        name: "Viaje a París",
        destination: "París, Francia",
        totalBudget: 3000
    ))
}
