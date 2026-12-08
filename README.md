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

## Architecture

The app is split into three layers. Dependencies point one way: features use core, core knows nothing about features.

```
            PlacesApp  (composition root: picks the concrete dependencies)
                │
                ▼
         LocationsView ──► CustomLocationView
                │
                ▼
        LocationsViewModel
          │              │
          ▼              ▼
 LocationsRepository   URLOpener            ← protocols
          │              │
          ▼              ▼
 RemoteLocationsRepository   SystemURLOpener ← implementations
          │
          ▼
      HTTPClient
```

```
Places/
  App/
    PlacesApp.swift                  Composition root
  Core/                              Reusable, knows nothing about locations
    Networking/HTTPClient.swift      Generic "GET and decode" for any Decodable
    Networking/HTTPError.swift
    State/LoadState.swift            Generic loading / loaded / failed state
    URLOpening/URLOpener.swift       Protocol for handing a URL to the system
    URLOpening/SystemURLOpener.swift
  Features/
    Locations/
      Location.swift                 Model, validation, parsing of typed coordinates
      LocationsRepository.swift      Protocol the view model depends on
      RemoteLocationsRepository.swift
      LocationsViewModel.swift       Load, refresh and open; owns the screen state
      LocationsError.swift           Problems shown to the user
      LocationsView.swift
      LocationRow.swift
    CustomLocation/
      CustomLocationView.swift       Form for typed coordinates
      CoordinateField.swift          One labelled coordinate field, used twice
  Wikipedia/
    WikipediaDeepLink.swift          Builds the wikipedia://places URL
  Localizable.xcstrings              English and Dutch
PlacesTests/
  Support/                           Network stub, repository stub, URL opener spy, fixtures
```

Adding a feature means adding a folder under `Features/` that reuses `Core/`. Swapping the data source (a cache, another backend) means writing another `LocationsRepository`; nothing else changes.

## Choices

- **Dependency injection through protocols.** The view model receives a `LocationsRepository` and a `URLOpener`. The app passes the real ones in one place, `PlacesApp`; tests pass a stub and a spy.
- **Swift Concurrency.** Networking is `async`/`await`, the view model is `@MainActor` and `@Observable`, and the project uses the Swift 6 language mode, so data races are compile errors. Loading runs in `.task`, which cancels it when the view goes away; a cancelled load is not reported as a failure.
- **Failures keep what the user has.** A failed first load shows a full-screen message with a retry button. A failed pull-to-refresh keeps the list on screen and shows an alert.
- **Validation on both sides.** Places drops out-of-range entries from the feed and refuses them in the form. Wikipedia validates what it receives, because any app can call the link.
- **Accessibility.** Each row is read by VoiceOver as one element ("Amsterdam, latitude 52.35475, longitude 4.83392") with a hint for what tapping does. The coordinate fields carry their name as label. Text uses system text styles, so it follows Dynamic Type. Loading, error and empty states are text and icons, not colour alone. Wikipedia itself shows Places as a list instead of a map when VoiceOver is on, and the location link works with that.
- **Localisation.** All text is in a String Catalog, in English and Dutch. Coordinates are shown in the user's number format; the form accepts both a decimal point and a decimal comma.
- **Locations without a name.** The feed has one; it is shown as "Unnamed Location" with its coordinates.
- **Wikipedia not installed.** Opening the link fails, and the app shows an alert saying so.

## Tests

36 test cases, written with Swift Testing. Each suite covers one unit through its public behaviour:

| Suite | What it protects |
| --- | --- |
| `HTTPClientTests` | Decoding a successful response; failing on bad status codes, mismatching bodies and transport errors. Runs against a stubbed `URLProtocol`, so the real `URLSession` code path is exercised without the network. |
| `RemoteLocationsRepositoryTests` | The feed format (including the entry without a name), dropping invalid entries, and the feed URL. |
| `LocationTests` | Coordinate bounds and parsing of typed input, including decimal commas and non-numbers. |
| `WikipediaDeepLinkTests` | The link format, which is the contract with the Wikipedia app. |
| `LocationsViewModelTests` | Load, failure, retry, refresh (success and failure), and opening a location with Wikipedia installed and not installed. |

The Wikipedia change has its own tests in `NSUserActivity+WMFExtensionsTest.m`, covering valid, missing and invalid coordinates.

## Not included

- Looking up a custom location by name or address; the form takes coordinates.
- UI tests. The flow from Places into Wikipedia was checked by hand on the simulator, because an automated test would need the modified Wikipedia app installed.
- An app icon.
