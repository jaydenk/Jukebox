import Foundation

// Standalone verification of the music app running-state tracker.
// Compiled together with the real source file (no copies). Run via:
//
//   swiftc Jukebox/Utilities/RunningAppTracker.swift \
//          scripts/verify-running-app-tracker.swift -o "$TMPDIR/verify-running-app-tracker" \
//     && "$TMPDIR/verify-running-app-tracker"

func expect(_ condition: Bool, _ message: String) {
    if !condition {
        FileHandle.standardError.write(Data("FAIL: \(message)\n".utf8))
        exit(1)
    }
}

final class FakeProcess: TrackedProcess {
    let processIdentifier: pid_t
    let bundleIdentifier: String?
    var isTerminated = false
    init(pid: pid_t, bundleID: String) {
        processIdentifier = pid
        bundleIdentifier = bundleID
    }
}

@main
struct VerifyRunningAppTracker {
    static func main() {
        let spotify = "com.spotify.client"
        let music = "com.apple.Music"
        var listed: [FakeProcess] = []
        var lookups = 0
        let lookup: (String) -> [FakeProcess] = { bundleID in
            lookups += 1
            return listed.filter { $0.bundleIdentifier == bundleID }
        }
        var tracker = RunningAppTracker<FakeProcess>()

        expect(!tracker.refresh(bundleID: spotify, lookup: lookup), "nothing listed: not running")

        let app = FakeProcess(pid: 100, bundleID: spotify)
        listed = [app]
        expect(tracker.refresh(bundleID: spotify, lookup: lookup), "listed and alive: running")

        // Regression: the system's running-application list transiently omits a live app
        // around its play/pause events (measured: 17 empty answers in 50 s of pause/play,
        // none while idle). An empty list must not override a process known to be alive.
        listed = []
        lookups = 0
        expect(tracker.refresh(bundleID: spotify, lookup: lookup),
               "empty lookup while the tracked process is alive: still running")
        expect(lookups == 0, "a live tracked process is trusted without asking the list")
        listed = [app]

        // The process really exits.
        app.isTerminated = true
        listed = []
        expect(!tracker.refresh(bundleID: spotify, lookup: lookup), "tracked process terminated: not running")

        // A terminate notification can arrive while the process still looks alive.
        let second = FakeProcess(pid: 200, bundleID: spotify)
        listed = [second]
        expect(tracker.refresh(bundleID: spotify, lookup: lookup), "relaunched: running")
        expect(!tracker.refresh(bundleID: spotify, excluding: 200, lookup: lookup),
               "the process a terminate notification reports is not counted, even if still listed")

        // Launch through a short-lived stub: the stub's exit must hand over to the real process.
        let stub = FakeProcess(pid: 300, bundleID: spotify)
        let real = FakeProcess(pid: 301, bundleID: spotify)
        listed = [stub]
        expect(tracker.refresh(bundleID: spotify, lookup: lookup), "stub listed: running")
        listed = [stub, real]
        expect(tracker.refresh(bundleID: spotify, excluding: 300, lookup: lookup),
               "stub terminated while the real process is listed: running")
        stub.isTerminated = true
        listed = []
        expect(tracker.refresh(bundleID: spotify, lookup: lookup),
               "tracking moved to the real process, so a later empty lookup does not matter")

        // Switching the connected app must not keep trusting the other app's process.
        expect(!tracker.refresh(bundleID: music, lookup: lookup),
               "connected app changed to one that is not running: not running")

        print("verify-running-app-tracker: all checks passed")
    }
}
