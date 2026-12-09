# Places

A SwiftUI app that lists locations and opens them in the Places tab of a modified Wikipedia iOS app.

<p>
  <img src="docs/screenshots/list-light.png" width="240" alt="The list of locations in light mode">
  <img src="docs/screenshots/list-dark.png" width="240" alt="The list of locations in dark mode">
  <img src="docs/screenshots/form.png" width="240" alt="The custom location form with coordinates entered">
</p>

## What it does

- Fetches locations from <https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json> and shows them in a list.
- Tapping a location opens the Wikipedia app on its Places tab, centered on that location.
- The Custom Location button opens a form where you enter your own latitude and longitude and open those in Wikipedia.

## Running it

1. Build and run the modified Wikipedia app (see below) on a simulator or device, so the `wikipedia://` scheme is registered.
2. Open `Places.xcodeproj` and run the `Places` scheme on the same simulator or device.
3. Tap a location.

Both projects were built and tested with Xcode 27. Places targets iOS 17 and has no third-party dependencies; its app icon is an Icon Composer file, which needs Xcode 26 or later. The Wikipedia app needs Xcode 27.1 or later, because its own code uses APIs from that SDK.

Run the tests with ⌘U, or:

```sh
xcodebuild test -project Places.xcodeproj -scheme Places -destination 'platform=iOS Simulator,name=iPhone 17'
```

## The Wikipedia change

The change lives on the [`places-deeplink-coordinates`](https://github.com/StijnSmit/wikipedia-ios/tree/places-deeplink-coordinates) branch of my fork of [wikipedia-ios](https://github.com/wikimedia/wikipedia-ios). The full diff is in [this pull request](https://github.com/StijnSmit/wikipedia-ios/pull/1).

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

Invalid or missing coordinates fall back to the existing behavior (Places at the current location), so existing links keep working. You can try the link without the Places app:

```sh
xcrun simctl openurl booted "wikipedia://places?lat=52.3547498&lon=4.8339215"
```

## Architecture

The app follows the data flow Apple describes for SwiftUI and uses in its own sample apps: views are plain structs that render state, and an `@Observable` model object, owned by the view with `@State`, holds that state and the actions on it. Everything the model needs from the outside world is a protocol, passed in through its initializer.

```
            PlacesApp  (composition root: picks the concrete dependencies)
                │
                ▼
         LocationsView ──► CustomLocationView
                │
                ▼
          LocationsModel
          │              │
          ▼              ▼
 LocationsRepository   URLOpener              ← protocols
          │              │
          ▼              ▼
 RemoteLocationsRepository   SystemURLOpener  ← structs
          │
          ▼
      HTTPClient                              ← protocol
          │
          ▼
  URLSessionHTTPClient                        ← struct
```

Every dependency is a `Sendable` protocol implemented by a struct, so it is safe to use from any task, and a test can replace it with a stub.

The code is split into three areas. Dependencies point one way: features use `Core` and `Wikipedia`; neither of those knows about any feature.

```
Places/
  App/
    PlacesApp.swift                    Composition root
    FixtureLocationsRepository.swift   Fixed data for UI tests and previews; debug builds only
    UnavailableURLOpener.swift         Fails to open anything, for the UI test of the alert; debug builds only
  Core/                                Reusable, knows nothing about locations
    Networking/HTTPClient.swift        Protocol: download data, decode any Decodable
    Networking/URLSessionHTTPClient.swift
    Networking/HTTPError.swift
    State/LoadState.swift              Generic loading / loaded / failed state
    URLOpening/URLOpener.swift         Protocol: hand a URL to the system
    URLOpening/SystemURLOpener.swift
    Motion/                            Animations that step aside for Reduce Motion
    Views/                             Shared button and press style
  Wikipedia/                           Everything about linking into Wikipedia
    WikipediaDestination.swift         The places in Wikipedia a link can open, and their URLs
    WikipediaOpenable.swift            Protocol: something that can be opened in Wikipedia
  Features/
    Locations/
      Location.swift                   Model, validation, parsing of typed coordinates
      Location+WikipediaOpenable.swift Where a location opens in Wikipedia
      LocationsRepository.swift        Protocol: where locations come from
      RemoteLocationsRepository.swift
      LocationsModel.swift             Load, refresh and open; owns the screen state
      LocationsError.swift             Problems shown to the user
      LocationsView.swift
      LocationsHeader.swift
      LocationRow.swift
      PinBadge.swift
    CustomLocation/
      CustomLocationView.swift         Form for typed coordinates
      CoordinateField.swift            One labeled coordinate field, used twice
  Resources/Assets.xcassets            Theme colors, light and dark
  Localizable.xcstrings                English and Dutch
PlacesTests/                           Mirrors the folders of the app
  App/
  Core/Networking/
  Features/Locations/
  Wikipedia/
  Support/                             Stubs, a spy and fixtures
PlacesUITests/                         Click-through tests, including the jump into Wikipedia
  Support/                             Base class that launches the app with fixed data
```

### Extending it

| To | Do this |
| --- | --- |
| Open something else in Wikipedia, such as an article | Add a case and its URL to `WikipediaDestination`. |
| Make another model openable in Wikipedia | Conform it to `WikipediaOpenable`. `LocationsModel.open` already accepts any such item. |
| Get locations from somewhere else, such as a cache | Write another `LocationsRepository` and pass it in `PlacesApp`. |
| Call another endpoint | Use `HTTPClient.get` with your own `Decodable` type. |
| Add a screen | Add a folder under `Features/` with its view and model; reuse `LoadState` and the `Core` protocols. |

## Design

The look borrows from the Wikipedia app it opens: the same blue accent, green map pins, and gray and paper backgrounds, taken from Wikipedia's own theme, with serif titles over a sans-serif body. Colors live in the asset catalog with a light and a dark variant.

Motion is small and has a job: rows fade and rise in one after another when the list loads, the loading, list and error states cross-fade, a row gives way slightly under a press and its pin bounces, and the validation message slides in. A light haptic marks the jump to Wikipedia. All of it goes through one `motion` modifier that does nothing when Reduce Motion is on.

## Choices

- **Swift Concurrency.** Networking is `async`/`await`, the model is `@MainActor`, and the project uses the Swift 6 language mode, so data races are compile errors. Loading runs in `.task`, which cancels it when the view goes away; a canceled load is not reported as a failure.
- **Failures keep what the user has.** A failed first load shows a full-screen message with a retry button. A failed pull-to-refresh keeps the list on screen and shows an alert.
- **Validation on both sides.** Places drops out-of-range entries from the feed and refuses them in the form. Wikipedia validates what it receives, because any app can call the link.
- **Accessibility.** Each row is read by VoiceOver as one element ("Amsterdam, latitude 52.35475, longitude 4.83392") with a hint for what tapping does. The coordinate fields carry their name as label. Text uses system text styles, so it follows Dynamic Type. Loading, error and empty states are text and icons, not color alone. Secondary text uses a theme color with enough contrast on both backgrounds, and a UI test runs Apple's accessibility audit on every screen. Wikipedia itself shows Places as a list instead of a map when VoiceOver is on, and the location link works with that.
- **Localization.** All text is in a String Catalog, in English and Dutch. Coordinates are shown in the user's number format; the form accepts both a decimal point and a decimal comma.
- **Locations without a name.** The feed has one; it is shown as "Unnamed Location" with its coordinates.
- **Previews.** The list, the failed load and the form have SwiftUI previews. They run on the same fixed data as the UI tests, which is the dependency injection paying off.
- **Wikipedia not installed.** Opening the link fails, and the app shows an alert saying so.

## Tests

### Unit tests

Written with Swift Testing. Each suite covers one unit through its public behavior:

| Suite | What it protects |
| --- | --- |
| `URLSessionHTTPClientTests` | Returning the body of a successful response; failing on bad status codes, non-HTTP responses and transport errors. Runs against a stubbed `URLProtocol`, so the real `URLSession` code path is exercised without the network. |
| `HTTPClientTests` | Decoding a body into a type, and failing when it does not match. |
| `RemoteLocationsRepositoryTests` | The feed format (including the entry without a name) and dropping invalid entries. |
| `LocationTests` | Coordinate bounds, parsing of typed input (including decimal commas and non-numbers), and where a location opens in Wikipedia. |
| `WikipediaDestinationTests` | The link format, which is the contract with the Wikipedia app. |
| `FixtureLocationsRepositoryTests` | When the app swaps the network feed for fixed data. |
| `LocationsModelTests` | Load, failure, retry, refresh (success, failure and cancellation), and opening an item with Wikipedia installed and not installed. |

### UI tests

Written with XCUITest. They click through the real app. The app is launched with fixed locations instead of the network feed (`FixtureLocationsRepository`, chosen through a launch environment variable and compiled into debug builds only), so the tests do not depend on the feed being online. Two of its scenarios change between calls, so a retry can be seen to succeed and a refresh to fail. A second variable, `UI_TEST_WIKIPEDIA=unavailable`, makes opening Wikipedia fail, so the alert can be tested on a simulator that has Wikipedia installed.

| Suite | What it protects |
| --- | --- |
| `LocationsUITests` | The list shows the locations; a retry after a failed load shows them; a failed pull to refresh alerts and keeps them; an empty feed says so; an alert appears when Wikipedia cannot be opened. |
| `CustomLocationUITests` | Open in Wikipedia stays disabled until the coordinates are valid; an alert appears on the list when Wikipedia cannot be opened; Cancel closes the form. |
| `AccessibilityUITests` | Every screen (list, failed load, form, form with its validation message) passes Apple's accessibility audit: contrast, hit regions, traits and element descriptions. |
| `WikipediaDeepLinkUITests` | Tapping a location, and opening a custom one, brings Wikipedia to the foreground on its Places tab. Covered both when Wikipedia is not running and when it is already open on another tab. |

`WikipediaDeepLinkUITests` needs the modified Wikipedia app installed on the same simulator; without it those tests are skipped, not failed. They check that Wikipedia lands on the Places tab. That the map shows the right coordinates is covered by the unit tests on both sides of the link (`WikipediaDestinationTests` here, `NSUserActivity+WMFExtensionsTest.m` in Wikipedia).

The Wikipedia change has its own tests in `NSUserActivity+WMFExtensionsTest.m`, covering valid, missing and invalid coordinates.

## Not included

- Looking up a custom location by name or address; the form takes coordinates.
