// POIDataModel.swift
// POIList
//
// Created by Oleksii Kirizii on 16.08.25.
//


import Foundation

struct POIDataModel: Codable {
  let id: Int
  let name: String
  let description: String
  let photo: String
  let address: String
  let latitude: Double
  let longitude: Double
}
