//
//  AddToFavoritesEvent.swift
//  POIList
//
//  Created by Oleksii on 02.10.25.
//

import Foundation

import Foundation

struct AddToFavoritesEvent: AnalyticsEvent {

  private(set) var defaultEventName = "add_poi_to_favorites"
  private let poiID: Int

  init(id: Int) {
    poiID = id
  }
}
