import Testing
@testable import Places

/// Compares against the English text, so it expects the simulator to run in English.
struct LocationsErrorTests {
    @Test func failedRefreshSaysWhatHappenedAndWhatToDo() {
        #expect(LocationsError.refreshFailed.errorDescription == "Could Not Refresh Locations")
        #expect(LocationsError.refreshFailed.recoverySuggestion == "Check your connection and try again.")
    }

    @Test func unavailableWikipediaSaysWhatHappenedAndWhatToDo() {
        #expect(LocationsError.wikipediaUnavailable.errorDescription == "Wikipedia Could Not Be Opened")
        #expect(LocationsError.wikipediaUnavailable.recoverySuggestion == "Install the modified Wikipedia app and try again.")
    }
}
