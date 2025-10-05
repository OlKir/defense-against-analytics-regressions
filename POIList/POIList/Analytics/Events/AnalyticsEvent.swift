// AnalyticsEvent.swift
// POIList
//
// Created by Oleksii Kirizii on 17.08.25.
//


import Foundation

/// Protocol for analytics event data model
protocol AnalyticsEvent: Codable {

  var defaultEventName: String { get }
  
  var excludeFromUITestEvaluation: Bool { get }

}

extension AnalyticsEvent {

  var parameters: [String: Any] {

    let mirror = Mirror(reflecting: self)

    var allParameters: [String: Any] = [:]
    for property in mirror.children {
      
      // Don't report parameter in case when it's optional and contains nil
      if case Optional<Any>.none = property.value { continue }

      guard let propertyLabel = property.label else { continue }
      
      // Event name itself should excluded from parameters
      guard propertyLabel != "defaultEventName" else { continue }

      let propertyKey = String.convertToSnakeCase(propertyLabel)
      
      allParameters[propertyKey] = property.value
    }
    return allParameters
  }
  
  var requiresExternalId: Bool {
    return false
  }
  
  var excludeFromUITestEvaluation: Bool {
    return false
  }
  
  func name(for service: AnalyticsServiceType) -> String {
    return self.defaultEventName
  }
  
  func toJSONData() -> Data? {
    var normalisedParameters: [String: String] = [:]
    for (parameter, value) in self.parameters {
      normalisedParameters[parameter] = "\(value)"
    }
    let eventData = AnalyticsEventData(eventName: self.name(for: .uiTest),
                                               eventParameters: normalisedParameters)
    do {
      let encoder = JSONEncoder()
      encoder.outputFormatting = .prettyPrinted
      return try encoder.encode(eventData)
    } catch {
      assert(false, "Event \(self.defaultEventName) could not be encoded: \(error.localizedDescription)")
      return nil
    }
  }
  
}
