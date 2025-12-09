# TripPlanner – Travel Planning Application

A modern iOS application for planning and managing trips, built with SwiftUI and the MVVM architecture.

## Key Features

### Trip Management

* Create, edit, and delete trips
* Organize trips by days with detailed activities
* Real-time budget tracking
* Save trip photos

### Activity Planning

* Add activities with schedules and locations
* Custom categories (Lodging, Food, Transport, Sightseeing, etc.)
* Task completion system
* Integrated location search

### MapKit Integration

* View all activities on an interactive map
* Routes between locations
* Category-based custom annotations
* Realistic 3D view

### Document Management

* Store important travel documents (passports, tickets, reservations)
* Document categorization
* Document previews
* PDF and image importing

### CloudKit Sync

* Automatic iCloud backup
* Cross-device synchronization
* iCloud account management

### PDF Export

* Create professional itineraries
* Beautiful multi-page design with complete details
* Share directly from the app

## Architecture

### MVVM (Model–View–ViewModel)

The app follows the MVVM pattern for a clear separation of responsibilities:

```
Models/
├── Trip.swift           # Trip main model
├── TripDay.swift        # Trip day model
├── Activity.swift       # Activity model
└── TripDocument.swift   # Document model

ViewModels/
├── TripListViewModel.swift      # Trip list logic
└── TripDetailViewModel.swift    # Trip detail logic

Views/
├── TripListView.swift           # Main list view
├── TripDetailView.swift         # Detail view
├── AddEditTripView.swift        # Create/Edit trip view
├── DayDetailView.swift          # Trip day view
├── AddActivityView.swift        # Activity view
├── TripMapView.swift            # Map view
└── DocumentsView.swift          # Documents view

Services/
├── CloudKitManager.swift        # CloudKit management
└── PDFExportService.swift       # PDF generation
```

## Requirements

* iOS 17.0+
* Xcode 15.0+
* Swift 5.9+
* Apple Developer account (for CloudKit)

## Setup

### 1. Clone the project

```bash
cd /Users/dianamaldonado/Documents/projects/TripPlanner
```

### 2. Configure CloudKit

1. Open the project in Xcode
2. Go to **Signing & Capabilities**
3. Enable **iCloud**
4. Select **CloudKit**
5. Create a CloudKit container or use the default one

### 3. Configure Capabilities

Make sure the following capabilities are enabled:

* iCloud (CloudKit)
* Maps
* Location Services (optional, for user location)

### 4. Run Tests

```bash
# From terminal
xcodebuild test -scheme TripPlanner -destination 'platform=iOS Simulator,name=iPhone 15'

# Or from Xcode
Cmd + U
```

## Testing

The app includes complete unit tests for:

* Data models (Trip, Activity, TripDay, Document)
* Budget calculations
* ViewModel logic
* Filtering and search
* State management

Test coverage: 25+ test cases

## Technical Features

### CloudKit

* Private cloud storage
* Automatic syncing
* Asset management (images)
* Bidirectional CKRecord ↔ Swift model conversion

### MapKit

* Custom annotations
* Routes between locations
* Automatic region calculation
* Location search with MKLocalSearch

### PDF Export

* Built with `UIGraphicsPDFRenderer`
* Professional multi-page layout
* Full itinerary information
* Share via `UIActivityViewController`

### SwiftUI

* Modern navigation with NavigationStack
* Smooth animations
* Integrated search
* PhotosPicker for images
* FileImporter for documents

## Usage

### Create a Trip

1. Tap the "+" button on the main screen
2. Fill out the trip information
3. Optionally add a photo
4. Save the trip

### Add Days and Activities

1. Open the trip details
2. Tap **Add Day**
3. Inside each day, add activities
4. Fill in schedule, location, and cost

### View on Map

1. From the trip details, tap **View Map**
2. See all activities with their locations
3. Toggle routes using the top button

### Export PDF

1. Open the trip details
2. Tap the menu (three dots)
3. Select **Export PDF**
4. Share the generated PDF

## Future Improvements

* [ ] iOS widget for upcoming trips
* [ ] Weather API integration
* [ ] Share trips with other users
* [ ] Full offline mode
* [ ] Apple Watch app
* [ ] Calendar integration
* [ ] Activity reminders
* [ ] Trip photo gallery

## License

This project is open source and available for personal and educational use.

## Author

Diana Maldonado
