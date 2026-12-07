# Places

A SwiftUI app that lists locations and opens them in the Places tab of a modified Wikipedia iOS app.

## What it does

- Fetches locations from <https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json> and shows them in a list.
- Tapping a location opens the Wikipedia app on its Places tab, centred on that location.
- The toolbar button opens a form where you enter your own latitude and longitude and open those in Wikipedia.

## Running it

1. Build and run the modified Wikipedia app (see below) on a simulator or device, so the `wikipedia://` scheme is registered.
2. Open `Places.xcodeproj` and run the `Places` scheme on the same simulator or device.
3. Tap a location.

Requires Xcode 16 or later. The app targets iOS 17 and has no third-party dependencies.

Run the tests with ⌘U, or:

```sh
xcodebuild test -project Places.xcodeproj -scheme Places -destination 'platform=iOS Simulator,name=iPhone 17'
```

## The Wikipedia change

The change lives on the `places-deeplink-coordinates` branch of my fork of [wikipedia-ios](https://github.com/wikimedia/wikipedia-ios): **TODO: add fork link**.

Wikipedia already handled `wikipedia://places`, which opens the Places tab at the user's current location. The change adds optional coordinates to that existing link:

```
wikipedia://places?lat=52.3547498&lon=4.8339215
```

| File | Change |
| --- | --- |
| `NSUserActivity+WMFExtensions.h/.m` | Parses `lat` and `lon`, validates them, stores them on the Places activity, and exposes them as `wmf_placesLocation`. |
| `WMFAppViewController.swift` | When the Places activity has a location, passes it to the Places screen. |
| `PlacesViewController.swift` | `showLocation(_:)` moves the map there, searches that area, and stops the map from jumping to the current location afterwards. |
| `NSUserActivity+WMFExtensionsTest.m` | Tests for valid, missing and invalid coordinates. |

Invalid or missing coordinates fall back to the existing behaviour (Places at the current location), so existing links keep working. You can try the link without the Places app:

```sh
xcrun simctl openurl booted "wikipedia://places?lat=52.3547498&lon=4.8339215"
```

## Structure

```
Places/
  PlacesApp.swift               App entry point
  Locations/
    Location.swift              Model, validation, parsing of user-entered coordinates
    RemoteLocations.swift       Fetches and decodes the JSON
    LocationsViewModel.swift    Loading / loaded / failed state
    LocationsView.swift         The list screen
    LocationRow.swift           One row
  CustomLocation/
    CustomLocationView.swift    Form for custom coordinates
  Wikipedia/
    WikipediaDeepLink.swift     Builds the wikipedia://places URL
PlacesTests/                    Swift Testing unit tests
```

## Choices

- **Swift Concurrency.** Networking is `async`/`await`, the view model is `@MainActor` and `@Observable`, and the project uses the Swift 6 language mode, so data races are compile errors. Loading runs in `.task`, which cancels it when the view goes away.
- **Testing.** The view model takes its fetch function as a parameter, so tests pass a closure instead of mocking the network. Decoding, coordinate validation, user-input parsing and URL building are pure functions with their own tests.
- **Validation.** Coordinates are checked on both sides: Places drops out-of-range entries from the feed and refuses them in the form, and Wikipedia validates what it receives, because any app can call the link.
- **Accessibility.** Each row is read by VoiceOver as one element ("Amsterdam, latitude 52.35475, longitude 4.83392") with a hint for what tapping does. Text uses system text styles, so it follows Dynamic Type. Loading, error and empty states are text, not colour alone. Wikipedia itself shows Places as a list instead of a map when VoiceOver is on, and the location link works with that.
- **Locations without a name.** The feed has one; it is shown as "Unnamed Location" with its coordinates.
- **Wikipedia not installed.** Opening the link fails, and the app shows an alert saying so.

## Not included

- Localisation: strings are English only, though they are written so a String Catalog can pick them up.
- Looking up a custom location by name or address; the form takes coordinates.
- UI tests and an app icon.
