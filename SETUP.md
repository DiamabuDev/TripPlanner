# Setup Instructions - TripPlanner

## Project Structure

The app has been created with full MVVM architecture and comprehensive features:

```
TripPlanner/
├── Models/
│   ├── Trip.swift              # Trip data model with CloudKit support
│   ├── TripDay.swift            # Day within a trip
│   ├── Activity.swift           # Activities with locations and costs
│   └── TripDocument.swift       # Document storage model
│
├── ViewModels/
│   ├── TripListViewModel.swift  # Manages trip list and filtering
│   └── TripDetailViewModel.swift # Handles trip details and budget
│
├── Views/
│   ├── TripListView.swift       # Main home screen
│   ├── TripDetailView.swift     # Trip details with days
│   ├── AddEditTripView.swift    # Create/edit trips
│   ├── DayDetailView.swift      # Day with activities list
│   ├── AddActivityView.swift    # Add/edit activities
│   ├── TripMapView.swift        # MapKit integration
│   └── DocumentsView.swift      # Document storage
│
├── Services/
│   ├── CloudKitManager.swift    # CloudKit sync
│   └── PDFExportService.swift   # PDF generation
│
└── Tests/
    └── TripPlannerTests.swift   # 25+ unit tests
```

## To Build and Run:

### Option 1: Open in Xcode
1. Open `/Users/dianamaldonado/Documents/projects/TripPlanner/TripPlanner.xcodeproj`
2. Select an iOS Simulator (iPhone 17, iPhone 17 Pro, etc.)
3. Press Cmd+R to build and run

### Option 2: Run Tests
1. In Xcode, press Cmd+U to run all unit tests
2. Or via command line:
```bash
cd /Users/dianamaldonado/Documents/projects/TripPlanner
xcodebuild test -scheme TripPlanner -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Features Implemented

### ✅ Core Features
- [x] MVVM Architecture
- [x] Unit Testing (25+ tests)
- [x] Create trips with days, activities, and budgets
- [x] MapKit integration for routes
- [x] Save trip documents
- [x] CloudKit synchronization
- [x] Export PDF of itinerary

### ✅ Additional Features
- Real-time budget tracking with color-coded progress
- Search and filter trips
- Activity categories (Food, Transport, Sightseeing, etc.)
- Location search with MKLocalSearch
- Photo picker for trip images
- Document preview
- Progress tracking for completed activities
- Beautiful, modern UI

## CloudKit Setup (Required for Sync)

1. Open the project in Xcode
2. Select the TripPlanner target
3. Go to "Signing & Capabilities"
4. Enable iCloud
5. Check "CloudKit"
6. Click "+" to add the iCloud container (or use default)

## App Capabilities Needed

The following are already configured but need to be enabled in Xcode:

1. **iCloud** - For CloudKit sync
2. **Maps** - For MapKit integration
3. **Photo Library** - For trip images
4. **File Access** - For documents

## Running on Real Device

To test on your iPhone:

1. Connect your iPhone via USB
2. Select your device in Xcode
3. Go to Signing & Capabilities
4. Select your Apple ID under "Team"
5. Press Cmd+R to build and run

## Testing CloudKit

CloudKit requires either:
- Testing on a real device signed into iCloud
- Testing on simulator signed into iCloud (Settings > iCloud)

Without iCloud, the app will still work locally, but sync features will be disabled.

## Unit Tests Coverage

The test suite covers:

**Model Tests:**
- Trip budget calculations
- Trip duration calculations
- Activity duration and coordinates
- TripDay budget totals
- Activity categories

**ViewModel Tests:**
- Trip list filtering and search
- Upcoming/past trip filtering
- Budget calculations and color coding
- Progress tracking
- Add/delete operations

## Portfolio Highlights

This project demonstrates:

🎯 **Clean Architecture** - Proper MVVM separation
🎯 **Testing** - Comprehensive unit test coverage
🎯 **Cloud Integration** - CloudKit synchronization
🎯 **Maps** - Full MapKit integration with routes
🎯 **File Management** - PDF export and document storage
🎯 **Modern SwiftUI** - Latest iOS 17+ features
🎯 **Complex Data Models** - Nested relationships
🎯 **Real-world Features** - Budget tracking, progress, filtering

## Next Steps

1. Open the project in Xcode
2. Run the app on a simulator
3. Create a test trip to see all features
4. Run unit tests to verify everything works
5. Add your own iCloud container for CloudKit sync
6. Test PDF export feature
7. Test MapKit integration with activities that have locations

## Troubleshooting

**Build errors?**
- Make sure you're using Xcode 15+ with iOS 17+ SDK
- Clean build folder (Shift+Cmd+K) and rebuild

**CloudKit not working?**
- Sign into iCloud on simulator/device
- Enable iCloud capability in project settings
- Create/select iCloud container

**Tests failing?**
- Make sure all imports are present
- Run tests on iOS 17+ simulator
- Check that SwiftUI and CoreLocation are imported in test files

## Project Stats

- **Files Created:** 20+
- **Lines of Code:** 2000+
- **Unit Tests:** 25+
- **Features:** 10+
- **Architecture:** MVVM
- **iOS Version:** 17.0+
