//
//  AddEditTripView.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import SwiftUI
import PhotosUI

struct AddEditTripView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: TripListViewModel

    @State private var name = ""
    @State private var destination = ""
    @State private var startDate = Date()
    @State private var endDate = Date().addingTimeInterval(86400 * 7)
    @State private var totalBudget = ""
    @State private var notes = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var imageData: Data?

    var isEditing: Bool {
        false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Trip name", text: $name)

                    TextField("Destination", text: $destination)

                    DatePicker("Start date", selection: $startDate, displayedComponents: .date)

                    DatePicker("End date", selection: $endDate, in: startDate..., displayedComponents: .date)
                }

                Section("Budget") {
                    TextField("Total budget", text: $totalBudget)
                        .keyboardType(.decimalPad)
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }

                Section("Image") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("Select image", systemImage: "photo")
                    }

                    if let imageData = imageData, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .cornerRadius(12)
                    }
                }
            }
            .navigationTitle("New Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTrip()
                    }
                    .disabled(name.isEmpty || destination.isEmpty)
                }
            }
            .onChange(of: selectedPhoto) { _, newValue in
                Task {
                    if let data = try? await newValue?.loadTransferable(type: Data.self) {
                        imageData = data
                    }
                }
            }
        }
    }

    private func saveTrip() {
        let budget = Double(totalBudget) ?? 0

        let trip = Trip(
            name: name,
            destination: destination,
            startDate: startDate,
            endDate: endDate,
            totalBudget: budget,
            imageData: imageData,
            notes: notes
        )

        Task {
            await viewModel.addTrip(trip)
            dismiss()
        }
    }
}

#Preview {
    AddEditTripView(viewModel: TripListViewModel())
}
