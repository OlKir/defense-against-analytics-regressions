// OpenScreenEvent.swift
// POIList
//
// Created by Oleksii Kirizii on 17.08.25.
//


import Foundation

enum ScreenName: String {
  case poiList
  case poiDetails
}

struct OpenScreenEvent: AnalyticsEvent {
  
  private(set) var defaultEventName = "open_screen"
  private let name: String

  init(screen: ScreenName) {
    name = screen.rawValue
  }
}
