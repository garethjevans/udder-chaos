# Udder Chaos engineering guide

Udder Chaos is a private iPhone newborn-tracking app written in Swift and SwiftUI.

## Architecture

- Use SwiftUI for UI and SwiftData for persistence.
- Keep the app local-first and dependency-free.
- Put reusable business logic outside views and cover it with unit tests.
- Treat medication as user-entered recording/reminder data, never medical advice.
- Do not add analytics, networking, or an OpenAI API without an explicit product decision.

## Verification

Build and test with the `UdderChaos` scheme on an iPhone simulator.
