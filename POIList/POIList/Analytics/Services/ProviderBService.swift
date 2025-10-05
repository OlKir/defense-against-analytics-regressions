// FirebaseAnalyticsService.swift
// POIList
//
// Created by Oleksii Kirizii on 17.08.25.
//


import Foundation

final class ProviderBService: AnalyticsService {
  
  func initialize() {
    print("Initialize Provider B")
  }
  
  func trackEvent(_ event: any AnalyticsEvent) {
    print("Track \(event.defaultEventName) for Provider B")
  }
  
}
