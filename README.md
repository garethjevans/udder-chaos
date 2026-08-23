# Udder Chaos

A private, local-first iPhone app for tracking breastfeeding sessions and medication events.

## Requirements

- macOS with full Xcode installed (Command Line Tools alone are not enough)
- iOS 18.0 or later
- An Apple Account added in Xcode for running on a physical iPhone

## Getting started

1. Install Xcode from the Mac App Store.
2. Launch Xcode once and allow it to install additional components.
3. If needed, select it from Terminal:
   `sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer`
4. Open `UdderChaos.xcodeproj`.
5. Select an iPhone Simulator and press Run.

The application bundle identifier is `com.garethevans.udderchaos`.

The first version has no third-party dependencies, backend, OpenAI API key, or paid Apple Developer membership requirement.

## Scope

- Start, pause, resume, and stop left/right breastfeeding sessions
- Add manual feed records with a custom start and finish time
- Log medication name, dose, time, and notes
- Record blood pressure, optional pulse, time, and notes
- Record baby weight in kilograms or pounds and ounces, with weight trends over time
- Log wet, dirty, or mixed nappies with a timestamp and comments
- View a combined chronological timeline
- Remove entries from the timeline with a labelled swipe action
- Tap or swipe a timeline entry to edit its recorded values
- Review daily left/right feeding durations and counts
- Persist everything locally with SwiftData

Speech input, reminders, CloudKit sharing, widgets, and Live Activities are intentionally deferred.
