// AnalyticsEventData.swift
// POIList
//
// Created by Oleksii Kirizii on 23.09.25.
//


import Foundation

/// Data model of event representation used for UITests. Must not be involved in production event tracking,
/// as it has no checks for event's name and parameters.
struct AnalyticsEventData: Codable, Equatable {
  let eventName: String
  let eventParameters: [String: String]
}
