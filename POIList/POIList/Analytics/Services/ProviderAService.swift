// FirebaseAnalyticsService.swift
// POIList
//
// Created by Oleksii Kirizii on 17.08.25.
//


import Foundation

final class ProviderAService: AnalyticsService {
  
  func initialize() {
    print("Initialize Provider A")
  }
  
  func trackEvent(_ event: any AnalyticsEvent) {
    print("Track \(event.defaultEventName) for Provider A")
  }
  
}
