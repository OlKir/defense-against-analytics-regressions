// POIListUITests.swift
// POIList
//
// Created by Oleksii Kirizii on 16.08.25.
//


import XCTest

final class POIListUITests: XCTestCase {
  
  /// Flag indicates if UI test is recording events.
  /// It should be set to false for normal testing routine
  private let isRecordingEvents = false

  override func setUpWithError() throws {
    continueAfterFailure = false
  }
  
  override func tearDownWithError() throws {

  }
  
  @MainActor
  func testAddToFavorites() throws {
    let app = Self.createApp(isRecording: isRecordingEvents)
    app.launch()
    
    let mockedPOI = POIDataSource().pois
    app.collectionViews["List of attractions"].cells.firstMatch.tap()

    let firstPOIDescription = mockedPOI[0].name + " description"
    XCTAssert(app.staticTexts[firstPOIDescription].exists, "\(mockedPOI[0].name) description not visible after opening details!")

    app.buttons["Add to favorites"].tap()

    self.checkAnalyticsEvents()
  }
}

private extension POIListUITests {
  
  static func createApp(for testMethodName: String = #function, isRecording: Bool) -> XCUIApplication {
    let app = XCUIApplication()
    
    guard let bracketIndex = testMethodName.firstIndex(of: "(") else {
      assertionFailure("Wrong test method name: \(testMethodName)")
      return app
    }
    let testName = String(testMethodName[..<bracketIndex])

    app.launchArguments.append("isUITesting")
    app.launchArguments.append("ui_test_name_" + testName)
    
    let mode = isRecording ? "record" : "check"
    app.launchArguments.append("ui_test_mode_\(mode)")
    
    return app
  }
  
  /// At the end of UI test checks that analytics events triggered during test corresponds to
  /// previously recorded events
  func checkAnalyticsEvents(file: StaticString = #file, line: UInt = #line) {
    XCTContext.runActivity(named: "Checking analytics events") { _ in
      let app = XCUIApplication()
      app.buttons["UITestAnalyticsButton"].tap()

      // After events are successfully checked on app's side it changes
      // access identifier for the button      
      let failButton = app.buttons.containing(NSPredicate(format: "identifier BEGINSWITH 'events_test_failed'")).firstMatch
      if failButton.waitForExistence(timeout: 3) == true {
        let failButtonIdentifier = failButton.identifier
        if let failMessageIndex = failButtonIdentifier.firstIndex(of: "|") {
          let failMessage = String(failButtonIdentifier[failButtonIdentifier.index(failMessageIndex, offsetBy: 1)...])
          XCTAssert(false, failMessage, file: file, line: line)
        }
        XCTAssert(false, "Events test fail button identifier: \(failButtonIdentifier)", file: file, line: line)
      }
      app.buttons["events_test_passed"].tap()
      if isRecordingEvents {
        print("Simulator's caches folder: " + (UIPasteboard.general.string ?? "unknown"))
      }
    }
  }
}
