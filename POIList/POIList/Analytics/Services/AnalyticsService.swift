// AnalyticsProvider.swift
// POIList
//
// Created by Oleksii Kirizii on 17.08.25.
//


import Foundation

/// Services involved in analytics
enum AnalyticsServiceType {
  // Provider A
  case providerA
  // Provider B
  case providerB

  // Tracking events for UI tests
  case uiTest
  
  // TODO: Future idea: displaying event in debug UI
  case qaPopup
}

protocol AnalyticsService {
  
  func initialize()
  
  func trackEvent(_ event: AnalyticsEvent)
  
}
