<img src="Images/icon.png" width="80" align="left">

# Jukebox

A macOS menu bar app for displaying and controlling the currently playing song from Spotify or Apple Music.

<br clear="left"/>

**Requires macOS 13 Ventura or later.**

## Install

[Download the latest release](https://github.com/jaydenk/Jukebox/releases/latest)

Jukebox checks for updates automatically via Sparkle.

## Usage

<p align="center">
  <img src="Images/LightModeScreenshot.png" width="400">
  <img src="Images/DarkModeScreenshot.png" width="400">
</p>

The app shows the currently playing song in the menu bar with an animated playback indicator and a progress line showing elapsed time. Clicking the menu bar item will present a window displaying details of the current track. Hovering over the album art gives you controls. Drag the scrub bar under the track details to seek.

You can also pin the now playing view as a floating window that stays visible while you work, with an optional always-on-top mode.

<p align="center">
  <img src="Images/preferences.png" width="500">
</p>

The preferences menu can be opened by right clicking the menu bar item.
From here you can change which app Jukebox gets music data from and the background that appears behind the album art.
Clicking the button next to the connect option gives you the prompt to connect the music app you choose.

## Changelog

### v1.4.0

- **Scrub bar in the popover** — the now playing popover has a scrub bar between the elapsed time and the track length. Drag it, or click anywhere along it, to seek
- **Popover closes on a second click** — on macOS 27 the popover could stay open: clicking the menu bar item again, or clicking anywhere else, did nothing until a neighbouring menu bar item was opened. Jukebox now ends the session itself when you click outside the popover, and right-clicking the item closes the popover before the menu opens
- **Popover and floating window take focus on macOS 27** — macOS 27 was refusing the request to make Jukebox the active app when the popover or floating window opened
- **Title shown at launch** — when Jukebox started while music was already playing, the menu bar item showed only its icon until the next track change
- **"Play something" while music is playing** — Jukebox could occasionally decide the music app had quit at the moment playback was paused or resumed, and show the empty state until the next track change. It now keeps track of the music app's process instead of re-checking the list of running apps
- **Smooth scrub bar after pinning** — pinning from the open popover left the floating window's scrub bar updating once a second instead of ten times a second
- **Less work while paused** — the playhead is no longer polled ten times a second while playback is paused; the once-a-second menu bar update still picks up a seek made in the music app
- **Quitting the music app** — Jukebox no longer sends requests to the music app as it shuts down (the playhead query, and the Apple Music artwork retries), a likely cause of Spotify occasionally reopening itself a few seconds after being quit
- **Corner resize polish** — resizing no longer jumps when you drag across the diagonal; the window stops growing at the edge of the screen instead of sliding under the menu bar; a click on the very tip of a corner no longer falls through to the window behind; the grip and controls hide if you let go outside the window; and a resize can no longer get stuck if the mouse-up is lost
- **Website link** — the Preferences link now goes to the Jukebox page at apps.jaydenkerr.net

### v1.3.6

- **Idle CPU fix** — Jukebox no longer uses around a third of a CPU core while sitting in the menu bar with Spotify or Apple Music closed. A position timer ran from launch and repeatedly asked the system whether the music app was running; that state is now tracked from launch and quit notifications instead
- **Lighter menu bar animation** — the menu bar item now redraws only as often as it needs to (30 fps while a long title scrolls, 12 fps for the bars, once a second for the progress line alone), roughly halving CPU use during playback

### v1.3.5

- **macOS 27 menu bar** — the menu bar item now uses the macOS 27 expanded interface session API, so the now playing popover takes part in keyboard navigation and menu tracking (slide from Jukebox to a neighbouring item and it switches like a menu). Earlier macOS versions keep the existing behaviour
- **Corner resize grips** — move the pointer towards any corner of the floating window and a grip appears; drag it to resize from that corner (the opposite corner stays put). On macOS 15 and later the pointer changes to the resize cursor over the grip
- **Floating window fixes** — the floating window can be dragged to move again, stays within its size limits (200–360 points) and no longer crashes while being resized or moved
- **Menu bar right-click** — on macOS 27 the right-click menu now opens below the menu bar instead of over it
- **Sparkle 2.10.1** — updater framework bumped from 2.9.1, picking up the macOS 27 delta-update fix, the 2.9.x security fixes and a fix for updates installing prematurely from Unicode-normalised paths
- **Under the hood** — clean build under Xcode 27 with no warnings; the last stray console prints now go through the debug logging facade

### v1.3.0

- **Resizable floating window** — drag any edge to resize the pinned now playing window; it stays square and remembers its size as well as its position
- **Right-click menu** — right-click the floating window to unpin, toggle "keep on top", open preferences, or quit (the hover pin button has been removed)
- **Seek from the floating window** — hover to reveal a progress bar you can click or drag to scrub, now working for both Spotify and Apple Music
- **Debug logging** — a new Debugging pane in Preferences captures diagnostic logs you can export with a bug report (see [Debug logging](#debug-logging) below)
- **Apple Music artwork on macOS 26** — album art now resolves for streamed Apple Music tracks on macOS 26.5, where the artwork data is delivered differently, with a short retry while it loads asynchronously
- **Stability fixes** — fixed a crash on macOS 26.5 when reading the location of streamed catalogue tracks, plus a macOS 15 artwork regression and a clipped Preferences window

### v1.2.1

- **Apple Music seek sync** — the menu bar progress line now follows seeks and scrubs on Apple Music tracks, including local files. Previously it would freeze at the old position until the next track, because Apple Music does not broadcast a notification when a local track is seeked
- **Album art for art-less tracks** — a track with no artwork no longer keeps showing the previously playing track's cover
- **Under the hood** — fixed the now playing view model being initialised twice, which was doubling background queries to the music app

### v1.2.0

- **Playback progress indicator** — a progress line below the menu bar icon shows elapsed track time, advancing in real-time during playback and freezing when paused
- **Disable animations** — new preference to disable bar oscillation and text scrolling for a quieter menu bar
- **Show playback progress toggle** — choose whether to display the progress line in preferences

### v1.1.0

- **Floating now playing window** — pin the now playing view as a floating window that stays visible while you work, with optional always-on-top mode and position memory
- **Improved multi-monitor support** — status bar icon and text now correctly fade on inactive screens, matching standard macOS behaviour
- **Three-state playback indicator** — animated bars when playing, pause icon when paused, stop icon when the music source is closed
- **Automatic updates** — Jukebox now checks for updates via Sparkle
- **Bug fixes** — fixed animation continuing after the music source was stopped or closed

### v1.0.1

- 30-second delay before hiding track info after pausing
- Launch at login support via LaunchAtLogin-Modern

## Debug logging

If you hit a problem (for example, missing album art), you can capture logs to send along
with a bug report:

1. Open **Preferences ▸ Debugging** and turn on **Enable debug logging**.
2. Reproduce the problem (e.g. play the track whose artwork is missing).
3. Click **Export Logs…**. Jukebox writes a `Jukebox-Diagnostics-<timestamp>.txt` file and
   reveals it in Finder.
4. Attach that file to your GitHub issue or email.

The log is stored locally at
`~/Library/Application Support/Jukebox/Logs/Jukebox.log` and is never sent anywhere unless
you export and share it. It records playback and artwork diagnostics (and, for internet
radio, the stream URL) — not the names of the tracks you play.

## Attributions

- [Sparkle](https://sparkle-project.org) for update delivery
- [LaunchAtLogin-Modern](https://github.com/sindresorhus/LaunchAtLogin-Modern)
- Basewarp shader by [trinketMage](https://www.shadertoy.com/view/tdG3Rd)
