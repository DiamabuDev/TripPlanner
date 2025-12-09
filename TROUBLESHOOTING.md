# Troubleshooting Guide - TripPlanner

## Fixed Issues

### ✅ EXC_BREAKPOINT Crash - FIXED
**Problem:** App was crashing with `EXC_BREAKPOINT (code=1, subcode=0x1882693b4)`

**Root Causes Fixed:**
1. ✅ **StateObject initialization** - Changed TripDetailView to use `@ObservedObject` instead of `@StateObject` in the init
2. ✅ **CloudKit error handling** - Added try-catch to prevent crashes when CloudKit is unavailable
3. ✅ **Array bounds checking** - Added safety checks for filtered trips array access
4. ✅ **Optional unwrapping** - Made CloudKit record parsing more defensive with default values

## Common Issues & Solutions

### Issue 1: App crashes on launch
**Solution:** The app now gracefully handles CloudKit being unavailable. It will show an empty trip list and allow you to create trips locally.

### Issue 2: "CloudKit not available" error
**Cause:** You're not signed into iCloud on the simulator/device

**Fix:**
1. Open Settings app on simulator
2. Sign in with Apple ID
3. Enable iCloud
4. Restart the app

### Issue 3: Files showing errors in Xcode
**Solution:**
1. In Xcode, select the blue "TripPlanner" folder
2. Drag the folders from Finder: Models, Views, ViewModels, Services
3. Make sure "Create groups" is selected
4. Make sure TripPlanner target is checked
5. Clean (Cmd+Shift+K) and Build (Cmd+B)

### Issue 4: "Cannot find type 'Trip'" errors
**Solution:** Make sure all files are added to the TripPlanner target:
1. Select any .swift file in Xcode
2. Open File Inspector (right panel)
3. Check that "TripPlanner" is checked under "Target Membership"

## Testing Without CloudKit

The app works perfectly without CloudKit! Here's what happens:

**✅ Works:**
- Creating trips
- Adding days and activities
- Budget tracking
- MapKit integration (with locations)
- PDF export
- Document storage

**❌ Doesn't work:**
- Cloud sync between devices
- Automatic backup

## Debug Tips

### Check Console Output
When the app runs, check the Xcode console (bottom panel) for these messages:
- `CloudKit fetch failed:` - Normal if not signed into iCloud
- `Failed to parse required Trip fields` - Indicates corrupted CloudKit data

### Enable All Breakpoints
If you want to catch crashes early:
1. Press Cmd+8 to open Breakpoint Navigator
2. Click + at bottom left
3. Select "Exception Breakpoint"
4. This will pause on any crash with more details

### Common Crash Locations
If it's still crashing, check:
1. **Line 44 in TripListView** - `await viewModel.loadTrips()` - CloudKit related
2. **Line 41 in TripListView** - `TripDetailView(trip: trip)` - ViewModel initialization
3. **TripDetailViewModel init** - Trip data validation

## Performance Tips

### Simulator Performance
- Use iPhone 17 or iPhone 17 Pro simulator
- Close other apps
- Reset simulator if sluggish: Device → Erase All Content and Settings

### Xcode Performance
- Clean build folder: Shift+Cmd+K
- Delete derived data:
  ```bash
  rm -rf ~/Library/Developer/Xcode/DerivedData/TripPlanner-*
  ```

## Testing Checklist

Before submitting to portfolio:

- [ ] App launches without crash
- [ ] Can create a new trip
- [ ] Can add days to trip
- [ ] Can add activities with locations
- [ ] Map shows activity locations
- [ ] Budget calculations work
- [ ] PDF export generates successfully
- [ ] Can add photos to trips
- [ ] Search filters trips correctly

## Still Having Issues?

### Quick Reset
```bash
cd /Users/dianamaldonado/Documents/projects/TripPlanner
xcodebuild clean
rm -rf ~/Library/Developer/Xcode/DerivedData/TripPlanner-*
```

Then restart Xcode and build again.

### Check These Files
If specific files are causing issues:
- `TripDetailView.swift:19` - ViewModel initialization
- `CloudKitManager.swift:43` - CloudKit queries
- `TripListViewModel.swift:48` - Trip loading
- `Trip.swift:93` - CloudKit record parsing

### Enable Verbose Logging
Add this to TripPlannerApp.swift:
```swift
init() {
    print("🚀 TripPlanner starting...")
    UserDefaults.standard.set(true, forKey: "CLOUDKIT_VERBOSE_LOGGING")
}
```

## Known Limitations

1. **CloudKit requires iOS Simulator 17.0+** - Make sure you're using latest Xcode
2. **MapKit requires location permissions** - Grant in Settings if needed
3. **Photo picker requires Photos permission** - Grant when prompted
4. **PDF generation is iOS only** - Won't work on macOS Catalyst

## Contact
If you're still experiencing issues, check:
- Console output in Xcode
- Crash logs in Organizer
- Breakpoint navigator for exception details
