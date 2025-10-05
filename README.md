# Defence Against Analytics Regressions
Small example demonstrating how to catch analytics regressions.

The talk itself describes a lightweight, repeatable way to catch analytics regressions in mobile apps before they silently damage your data. Using XCUITest snapshot testing of analytics events, we record a baseline of triggered events and automatically compare future runs for missing, extra, or parameter-drifted events. This example illustrates small amount of infrastructure needed: launch arguments/env vars, a test-only UI trigger, JSON snapshots, and diffing logic.

## Getting Started
1. Run `testAddToFavorites` - it will fail with message "Recorded events file not found in project. Please record events first." 
2. Switch `isRecordingEvents` flag in POIListUITests.swift to `true`
3. Run `testAddToFavorites` (approve pasteboard consent in the end)
4. Check Xcode's console for `Simulator's caches folder:` output
5. Open caches folder and copy `testAddToFavorites.json` to `EventsTests` folder in the project
6. Switch `isRecordingEvents` flag in POIListUITests.swift to `false`
7. Now you can __play__ with analytics events in the app (look for `analytics.trackEvent`), run `testAddToFavorites` and see different output on event's changes


## Most important components 
- UITestAnalyticsService.swift - contains logic for gathering, saving and comparing events
- AnalyticsEvent.swift - event protocol
- func testAddToFavorites() - UI test

