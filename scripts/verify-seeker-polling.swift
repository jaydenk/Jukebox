import Foundation

// Standalone verification of the seeker poll cadence policy.
// Compiled together with the real source file (no copies). Run via:
//
//   swiftc Jukebox/Utilities/SeekerPolling.swift \
//          scripts/verify-seeker-polling.swift -o "$TMPDIR/verify-seeker-polling" \
//     && "$TMPDIR/verify-seeker-polling"

func expect(_ condition: Bool, _ message: String) {
    if !condition {
        FileHandle.standardError.write(Data("FAIL: \(message)\n".utf8))
        exit(1)
    }
}

@main
struct VerifySeekerPolling {
    static func main() {
        var state = SeekerPollingState(isPlaying: true)

        expect(SeekerPolling.interval(for: state) == nil,
               "no surface on screen: the seeker poll is off")

        // Popover opens and closes.
        state.visibleSurfaces.insert(.popover)
        expect(SeekerPolling.interval(for: state) != nil, "popover visible: poll runs")
        state.visibleSurfaces.remove(.popover)
        expect(SeekerPolling.interval(for: state) == nil, "popover closed: poll stops")

        // Regression (pin from the open popover): the floating window is shown while the
        // popover is still animating closed, so the popover's close arrives AFTER the
        // window's show. The poll must survive that order.
        state.visibleSurfaces.insert(.popover)
        state.visibleSurfaces.insert(.floatingWindow)
        state.visibleSurfaces.remove(.popover)
        expect(SeekerPolling.interval(for: state) != nil,
               "popover close arriving after the floating window is shown keeps the poll running")

        // The same facts in the opposite order give the same answer.
        var reordered = SeekerPollingState(isPlaying: true)
        reordered.visibleSurfaces.insert(.popover)
        reordered.visibleSurfaces.remove(.popover)
        reordered.visibleSurfaces.insert(.floatingWindow)
        expect(SeekerPolling.interval(for: reordered) == SeekerPolling.interval(for: state),
               "cadence depends on what is visible, not on the order events arrived")

        // Live resize quiets the poll and restores it afterwards.
        state.isResizing = true
        expect(SeekerPolling.interval(for: state) == nil, "resizing: poll is quiet")
        state.isResizing = false
        expect(SeekerPolling.interval(for: state) != nil, "resize ended: poll resumes")

        // Hiding the window while a resize flag is latched must not leave the poll on.
        state.isResizing = true
        state.visibleSurfaces.remove(.floatingWindow)
        state.isResizing = false
        expect(SeekerPolling.interval(for: state) == nil,
               "window hidden: poll is off even after the resize flag clears")

        // Paused: the position is not advancing, so the fast poll stops even with a surface
        // on screen (the 1 Hz menu bar poll still picks up seeks). Playing resumes it.
        var paused = SeekerPollingState(visibleSurfaces: [.popover, .floatingWindow], isPlaying: false)
        expect(SeekerPolling.interval(for: paused) == nil, "paused: poll is off")
        paused.isPlaying = true
        expect(SeekerPolling.interval(for: paused) != nil, "playback resumed: poll runs again")

        print("verify-seeker-polling: all checks passed")
    }
}
