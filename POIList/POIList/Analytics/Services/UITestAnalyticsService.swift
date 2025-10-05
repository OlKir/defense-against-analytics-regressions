// UITestAnalyticsService.swift
// POIList
//
// Created by Oleksii Kirizii on 17.08.25.
//

// TODO: refactor when Button is removed
import UIKit

typealias AnalyticsEvents = [AnalyticsEventData]

final class UITestAnalyticsService {
  
  private weak var analyticsManager: AnalyticsManager?
  
  private let mode: UITestAnalyticsMode
  
  private var currentEvents: [AnalyticsEvent]
  
  private var handlerSet = false
  
  init(for mode: UITestAnalyticsMode, manager: AnalyticsManager) {
    self.mode = mode
    self.currentEvents = []
    self.analyticsManager = manager
  }
}

extension UITestAnalyticsService: AnalyticsService {
  
  func initialize() {
    // Additional initialization
  }
  
  func trackEvent(_ event: AnalyticsEvent) {
    guard event.excludeFromUITestEvaluation == false else {
      return
    }
    self.currentEvents.append(event)
  }
  
  func uiTestButtonHandler() {
    switch self.mode {
    case .record:
      self.saveEventsToFile()
    case .check:
      let result = self.compareEventsWithFile()
      self.updateActionButton(result)
    }
  }
  
}

private extension UITestAnalyticsService {
  
  enum TestResult {
    case passed
    case failed(String)
  }
  
  func saveEventsToFile() {
    var errorMessage: String?
    
    defer {
      if let message = errorMessage {
        analyticsManager?.uiTestButtonIdentifier = "events_test_failed|" + message
      } else {
        analyticsManager?.uiTestButtonIdentifier = "events_test_passed"
      }
    }
    
    let eventsToIncludeInUIEvaluation = self.currentEvents.filter { $0.excludeFromUITestEvaluation == false }
    var allEventsJson: [String] = []
    
    // We can't just convert the whole events array to JSON in one stroke
    // as compiler is not aware that stored values are structs.
    // Conformance to AnalyticsEvent doesn't guarantee this.
    for event in eventsToIncludeInUIEvaluation {
      if let jsonData = event.toJSONData(),
         let jsonString = String(data: jsonData, encoding: .utf8) {
        allEventsJson.append(jsonString)
      }
    }
    
    let eventsFileContent = "[" + allEventsJson.joined(separator: ",") + "]"
    
    guard let fileName = self.pathToEventsFile(),
          let eventFileData = eventsFileContent.data(using: .utf8) else {
      errorMessage = "Events can't be united to one file"
      return
    }
    
    do {
      try eventFileData.write(to: fileName)
    } catch {
      errorMessage = "Events file could't be saved: \(error.localizedDescription)"
    }

    UIPasteboard.general.string = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true)[0] as String
  }
  
  func compareEventsWithFile() -> TestResult {
    guard
      let testName = ProcessInfo.processInfo.uiTestName,
      let recordedEventsURL = Bundle.main.url(forResource: testName, withExtension: "json")
    else {
      return .failed("Recorded events file not found in project. Please record events first.")
    }
    
    do {
      let eventsData = try Data(contentsOf: recordedEventsURL)
      let events = try JSONDecoder().decode(AnalyticsEvents.self, from: eventsData)
      return self.check(events: events)
    } catch {
      return .failed("Reading recorded events file failed \(error.localizedDescription)")
    }
  }
  
  func pathToEventsFile() -> URL? {
    let path = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true)[0] as String
    let url = NSURL(fileURLWithPath: path)
    guard let testName = ProcessInfo.processInfo.uiTestName else {
      assert(false, "UI test name was not passed to the app")
      return nil
    }
    let fileName = testName + ".json"
    guard let pathComponent = url.appendingPathComponent(fileName) else {
      return nil
    }
    print("Recorded events file path: \(pathComponent.absoluteString)")
    return pathComponent
  }
  
  func check(events: [AnalyticsEventData]) -> TestResult {
    guard let testName = ProcessInfo.processInfo.uiTestName else {
      return .failed("UI test name was not passed to the app")
    }
    
    var gatheredEventsData: [AnalyticsEventData] = self.currentEvents.normalizedEventsData()
    
    // For each event from snapshot we try to find counterpart in freshly gathered events
    // and if we find a pair we remove event from both arrays.
    var snapshotEventsData = events
    while snapshotEventsData.isEmpty == false {
      guard let checkEvent = snapshotEventsData.first else {
        return .failed("No events in recorded events list")
      }
      var eventFound = false
      var eventNotFoundError: String?

      for i in 0..<gatheredEventsData.count {
        let event = gatheredEventsData[i]

        if event == checkEvent {
          eventFound = true
          gatheredEventsData.remove(at: i)
          break
        } else if event.eventName == checkEvent.eventName {
          eventNotFoundError = self.compareEventsParameters(recordedEvent: checkEvent,
                                                            currentEvent: event)
        }
      }

      if eventFound == false {
        if let errorMessage = eventNotFoundError {
          return .failed("In test \(testName) the event \(checkEvent.eventName) has a difference in parameters: \(errorMessage)")
        }
        
        return .failed("In test '\(testName)' the event '\(checkEvent.eventName)' was not emitted, even though it is in the recorded events json file")
      }
      
      snapshotEventsData.removeFirst()
    }
    
    let newEventNames: [String] = gatheredEventsData.compactMap { $0.eventName }
    
    if newEventNames.isEmpty == false {
      return .failed("For test '\(testName)' events '\(newEventNames.joined(separator: ", "))' were emitted during the run but absent in UI test recording json file. Check if the emission was correct and if yes, add them to the JSON file.")
    }
    
    return .passed
  }
  
  func updateActionButton(_ result: TestResult) {
    switch result {
    case .passed:
      analyticsManager?.uiTestButtonIdentifier = "events_test_passed"
    case .failed(let message):
      analyticsManager?.uiTestButtonIdentifier = "events_test_failed|" + message
    }
  }
  
  func compareEventsParameters(recordedEvent: AnalyticsEventData, currentEvent: AnalyticsEventData) -> String {
    var parameterErrorMessage: String?
    
    // First we check using recorded parameters as base
    for (key, value) in recordedEvent.eventParameters {
      if let parameterValue = currentEvent.eventParameters[key] {
        if parameterValue != value {
          parameterErrorMessage = "parameter '\(key)' was recorded with value '\(value)' but has '\(parameterValue)' now"
        }
      } else {
        parameterErrorMessage = "parameter '\(key)' was recorded but missing now"
      }
    }
    
    if let errorMessage = parameterErrorMessage {
      return errorMessage
    }
    
    // Now we check if new parameter was added
    for (key, value) in currentEvent.eventParameters where recordedEvent.eventParameters[key] == nil {
      parameterErrorMessage = "parameter '\(key)' was added with value '\(value)' but missing in recorded event"
    }
    
    if let errorMessage = parameterErrorMessage {
      return errorMessage
    }
    
    // Code can't detect difference, human analysis required
    return "recorded parameters \(recordedEvent.eventParameters), current parameters: \(currentEvent.eventParameters)"
  }
}

private extension Array where Element == AnalyticsEvent {
  
  func normalizedEventsData() -> [AnalyticsEventData] {
    return self.map {
      var normalisedParameters: [String: String] = [:]
      for (parameter, value) in $0.parameters {
        normalisedParameters[parameter] = "\(value)"
      }
      return AnalyticsEventData(eventName: $0.name(for: .uiTest), eventParameters: normalisedParameters)
    }
  }
}
