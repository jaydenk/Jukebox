//
//  RunningAppTracker.swift
//  Jukebox
//

import Foundation

/// The parts of NSRunningApplication the tracker needs, so the logic can be verified
/// without AppKit (see scripts/verify-running-app-tracker.swift).
protocol TrackedProcess {
    var processIdentifier: pid_t { get }
    var bundleIdentifier: String? { get }
    var isTerminated: Bool { get }
}

/// Answers "is the connected music app running?" by holding on to its process.
///
/// The system's running-application list cannot be trusted as an instantaneous answer:
/// `NSRunningApplication.runningApplications(withBundleIdentifier:)` transiently returns an
/// empty list for a live app around that app's play/pause events, which is exactly when
/// Jukebox asks. Once a live process has been found it is therefore trusted until it
/// terminates (or a terminate notification names it), and the list is only consulted when
/// no live process is held.
struct RunningAppTracker<Process: TrackedProcess> {

    private(set) var process: Process?

    /// Returns whether an app with `bundleID` is running.
    /// - Parameters:
    ///   - terminatedPID: the process a terminate notification is reporting. It can still
    ///     be listed, and still report `isTerminated == false`, while that notification is
    ///     being delivered.
    ///   - lookup: the system's running applications for a bundle identifier.
    mutating func refresh(bundleID: String,
                          excluding terminatedPID: pid_t? = nil,
                          lookup: (String) -> [Process]) -> Bool {
        func isLive(_ candidate: Process) -> Bool {
            candidate.bundleIdentifier == bundleID
                && !candidate.isTerminated
                && candidate.processIdentifier != terminatedPID
        }
        if let process, isLive(process) { return true }
        process = lookup(bundleID).first(where: isLive)
        return process != nil
    }
}
