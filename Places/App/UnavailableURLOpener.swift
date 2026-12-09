import Foundation

#if DEBUG
/// Opens nothing, as if Wikipedia were not installed; lets a UI test reach the alert on a simulator that has it.
struct UnavailableURLOpener: URLOpener {
    func open(_ url: URL) async -> Bool {
        false
    }
}
#endif
