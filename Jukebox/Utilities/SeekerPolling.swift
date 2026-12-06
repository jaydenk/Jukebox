//
//  SeekerPolling.swift
//  Jukebox
//

import Foundation

/// The now-playing surfaces that display the seeker position.
struct NowPlayingSurfaces: OptionSet {
    let rawValue: Int

    static let popover = NowPlayingSurfaces(rawValue: 1 << 0)
    static let floatingWindow = NowPlayingSurfaces(rawValue: 1 << 1)
}

/// Everything the seeker poll cadence depends on. The view model records these as facts
/// and derives the timer from them, so the order in which show/close/resize events arrive
/// cannot leave the timer in the wrong state.
struct SeekerPollingState: Equatable {
    var visibleSurfaces: NowPlayingSurfaces = []
    var isResizing = false
    var isPlaying = false
}

enum SeekerPolling {

    /// Poll interval used while a surface is showing the seeker.
    static let surfaceInterval: TimeInterval = 0.1

    /// The interval the seeker position should be polled at, or nil when it should not be
    /// polled at all. Pure: the same state always gives the same answer.
    static func interval(for state: SeekerPollingState) -> TimeInterval? {
        // Nothing on screen shows the seeker, so there is nothing to keep current.
        guard !state.visibleSurfaces.isEmpty else { return nil }
        // Position updates are quieted during a live resize of the floating window so the
        // only thing redrawing is the edge-pinned album art.
        guard !state.isResizing else { return nil }
        // While paused the position is not advancing, so the fast poll would only cost
        // Apple event round trips in both apps. The 1 Hz menu bar poll keeps running while
        // paused and still picks up a seek made in the music app, within about a second.
        guard state.isPlaying else { return nil }
        return surfaceInterval
    }
}
