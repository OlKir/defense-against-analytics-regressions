// AnalyticsManager.swift
// POIList
//
// Created by Oleksii Kirizii on 17.08.25.
//


import SwiftUI

@Observable
final class AnalyticsManager {
  
  var isUITesting: Bool {
    ProcessInfo.processInfo.isUITesting
  }
  
  var uiTestButtonIdentifier: String = "UITestAnalyticsButton"
  
  private var services: [AnalyticsService] = []
  
  init() {
    initialize()
    
    services.forEach {
      $0.initialize()
    }
  }
  
  func checkUITestEvents() {
    guard let uiTestService = services.first(where: {$0 is UITestAnalyticsService }) as? UITestAnalyticsService else {
      assertionFailure("UITestAnalyticsService not found")
      return
    }
    uiTestService.uiTestButtonHandler()
  }
  
}

extension AnalyticsManager: AnalyticsService {
  
  func initialize() {
    
    // Default services which are always register
    services = [ProviderAService(), ProviderBService()]
    
    guard ProcessInfo.processInfo.isUITesting else {
      return
    }
    let uiTestAnalyticsService = UITestAnalyticsService(for: ProcessInfo.processInfo.uiTestMode, manager: self)
    services.append(uiTestAnalyticsService)
  }
  
  func trackEvent(_ event: any AnalyticsEvent) {
    services.forEach {
      $0.trackEvent(event)
    }
  }
  
}
