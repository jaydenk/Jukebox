//
//  Constants.swift
//  Jukebox
//
//  Created by Sasindu Jayasinghe on 6/11/21.
//

import Foundation
import AppKit

enum Constants {
    
    enum AppInfo {
        static let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        static let repo = URL(string: "https://github.com/jaydenk/Jukebox")!
        static let website = URL(string: "https://apps.jaydenkerr.net/jukebox/")!
    }
    
    enum StatusBar {
        static let marqueeFont = NSFont.systemFont(ofSize: 13, weight: .medium)
        static let barAnimationWidth: CGFloat = 14
        static let statusBarButtonLimit: CGFloat = 200
        static let statusBarButtonPadding: CGFloat = 8
    }

    enum NowPlaying {
        static let windowSize = CGSize(width: 240, height: 240)   // default
        static let minWindowSize: CGFloat = 200
        static let maxWindowSize: CGFloat = 360
        static let cornerRadius: CGFloat = 12
        static let controlPadding: CGFloat = 10
        // Corner resize grips
        static let gripRevealRadius: CGFloat = 48   // cursor distance from a corner that reveals its grip
        static let gripHitSize: CGFloat = 24        // square grab area at each corner
        static let gripInset: CGFloat = 4           // grip arc inset from the window edge
        static let gripStrokeWidth: CGFloat = 3
    }
    
    enum Spotify {
        static let name = "Spotify"
        static let bundleID = "com.spotify.client"
        static let notification = "\(bundleID).PlaybackStateChanged"
    }
    
    enum AppleMusic {
        static let name = "Apple Music"
        static let bundleID = "com.apple.Music"
        static let notification = "\(bundleID).playerInfo"
    }

    enum Logging {
        static let subsystem = "com.jaydenkerr.Jukebox"
        static let enabledKey = "debugLoggingEnabled"
        static let logFileName = "Jukebox.log"
        static let maxLogBytes = 5 * 1024 * 1024  // 5 MB; rolls once to Jukebox.log.1
    }

}
