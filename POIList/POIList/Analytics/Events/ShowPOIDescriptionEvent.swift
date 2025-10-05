// ShowPOIDescription.swift
// POIList
//
// Created by Oleksii Kirizii on 17.08.25.
//


import Foundation

struct ShowPOIDescriptionEvent: AnalyticsEvent {
  
  private(set) var defaultEventName = "show_poi_description"
  private let poiID: Int

  init(id: Int) {
    poiID = id
  }
}
