//
//  TripMapView.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import SwiftUI
import MapKit

struct TripMapView: View {
    let trip: Trip
    @Environment(\.dismiss) private var dismiss
    @State private var position: MapCameraPosition = .automatic
    @State private var selectedActivity: Activity?
    @State private var showRoute = true

    var allActivities: [Activity] {
        trip.days.flatMap { $0.activities }.filter { $0.coordinate != nil }
    }

    var annotations: [ActivityAnnotation] {
        allActivities.map { ActivityAnnotation(activity: $0) }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Map(position: $position, selection: $selectedActivity) {
                    ForEach(annotations) { annotation in
                        Annotation(
                            annotation.activity.name,
                            coordinate: annotation.coordinate
                        ) {
                            ZStack {
                                Circle()
                                    .fill(categoryColor(annotation.activity.category))
                                    .frame(width: 40, height: 40)

                                Image(systemName: annotation.activity.category.icon)
                                    .foregroundColor(.white)
                                    .font(.system(size: 16))
                            }
                            .shadow(radius: 3)
                        }
                        .tag(annotation.activity)
                    }

                    if showRoute && allActivities.count > 1 {
                        MapPolyline(coordinates: allActivities.compactMap { $0.coordinate })
                            .stroke(.blue, lineWidth: 3)
                    }
                }
                .mapStyle(.standard(elevation: .realistic))
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                    MapScaleView()
                }

                if let selected = selectedActivity {
                    activityCard(selected)
                        .padding()
                        .transition(.move(edge: .bottom))
                }
            }
            .navigationTitle("Trip Map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showRoute.toggle()
                    } label: {
                        Image(systemName: showRoute ? "point.bottomleft.forward.to.point.topright.scurvepath.fill" : "point.bottomleft.forward.to.point.topright.scurvepath")
                    }
                }
            }
            .onAppear {
                if !allActivities.isEmpty {
                    let coordinates = allActivities.compactMap { $0.coordinate }
                    let region = calculateRegion(for: coordinates)
                    position = .region(region)
                }
            }
        }
    }

    @ViewBuilder
    private func activityCard(_ activity: Activity) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: activity.category.icon)
                    .foregroundColor(categoryColor(activity.category))
                    .font(.title2)

                VStack(alignment: .leading, spacing: 4) {
                    Text(activity.name)
                        .font(.headline)

                    Text(activity.location)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Button {
                    selectedActivity = nil
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }

            HStack {
                Label(activity.timeRange, systemImage: "clock")
                    .font(.caption)

                Spacer()

                if activity.cost > 0 {
                    Text(String(format: "$%.2f", activity.cost))
                        .font(.caption)
                        .fontWeight(.semibold)
                }
            }
            .foregroundColor(.secondary)

            if !activity.description.isEmpty {
                Text(activity.description)
                    .font(.caption)
                    .lineLimit(2)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 8)
    }

    private func categoryColor(_ category: ActivityCategory) -> Color {
        switch category {
        case .accommodation: return .blue
        case .food: return .orange
        case .transport: return .green
        case .activity: return .purple
        case .sightseeing: return .pink
        case .shopping: return .yellow
        case .entertainment: return .red
        case .other: return .gray
        }
    }

    private func calculateRegion(for coordinates: [CLLocationCoordinate2D]) -> MKCoordinateRegion {
        guard !coordinates.isEmpty else {
            return MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            )
        }

        var minLat = coordinates[0].latitude
        var maxLat = coordinates[0].latitude
        var minLon = coordinates[0].longitude
        var maxLon = coordinates[0].longitude

        for coordinate in coordinates {
            minLat = min(minLat, coordinate.latitude)
            maxLat = max(maxLat, coordinate.latitude)
            minLon = min(minLon, coordinate.longitude)
            maxLon = max(maxLon, coordinate.longitude)
        }

        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )

        let span = MKCoordinateSpan(
            latitudeDelta: (maxLat - minLat) * 1.5,
            longitudeDelta: (maxLon - minLon) * 1.5
        )

        return MKCoordinateRegion(center: center, span: span)
    }
}

struct ActivityAnnotation: Identifiable {
    let id = UUID()
    let activity: Activity
    var coordinate: CLLocationCoordinate2D {
        activity.coordinate ?? CLLocationCoordinate2D(latitude: 0, longitude: 0)
    }
}

#Preview {
    TripMapView(trip: Trip(
        name: "París",
        destination: "Francia",
        days: [
            TripDay(
                tripID: UUID(),
                date: Date(),
                activities: [
                    Activity(
                        dayID: UUID(),
                        name: "Torre Eiffel",
                        location: "París",
                        latitude: 48.8584,
                        longitude: 2.2945,
                        category: .sightseeing
                    )
                ]
            )
        ]
    ))
}
