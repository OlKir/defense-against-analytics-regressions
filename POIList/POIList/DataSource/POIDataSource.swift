// POIDataSource.swift
// POIList
//
// Created by Oleksii Kirizii on 16.08.25.
//


import Foundation

@Observable
@MainActor
final class POIDataSource {

  let pois: [POIDataModel]
  
  init() {
    do {
      pois = try Self.parsePOIs(from: mockData)
    } catch {
      assertionFailure("Failed to parse mock data \(error)")
      pois = []
    }
  }
  
  private let mockData: String = """
    [
        {
            "id": 0,
            "name": "Château de Chambord",
            "description": "Vast French Renaissance château commissioned by Francis I; famous for its double-helix staircase and the largest park-walled estate in Europe, centerpiece of the Loire Valley châteaux.",
            "photo": "chambord",
            "address": "Chambord, 41250, Loir-et-Cher, Centre-Val de Loire, France",
            "latitude": 47.6165,
            "longitude": 1.51667
        },
        {
            "id": 1,
            "name": "Hohenwerfen Castle",
            "description": "11th-century rock castle overlooking Werfen in the Salzach Valley; ‘sister’ to Hohensalzburg, now a museum with a falconry center and a famous filming location.",
            "photo": "hohenwerfen",
            "address": "Werfen, 5450, Salzburg, Austria",
            "latitude": 47.48194,
            "longitude": 13.18778
        },
        {
            "id": 2,
            "name": "Khotyn Fortress",
            "description": "Medieval fortification on the right bank of the Dniester in Khotyn, expanded in the 14th–15th centuries under Moldavian princes; site of major Ottoman–Polish conflicts.",
            "photo": "khotyn",
            "address": "Khotyn, 60000, Chernivtsi Oblast, Ukraine",
            "latitude": 48.52194,
            "longitude": 26.49833
        },
        {
            "id": 3,
            "name": "Himeji Castle",
            "description": "UNESCO-listed 'White Heron' castle, Japan’s best-preserved feudal fortress with a multi-bailey layout and original 17th-century wooden interiors.",
            "photo": "himeji",
            "address": "Himeji, 670-0012, Hyōgo Prefecture, Japan",
            "latitude": 34.83944,
            "longitude": 134.69389
        }
    ]
    """
  
}

private extension POIDataSource {
  enum POIParsingError: Error {
    case invalidStringEncoding
  }
  
  static func parsePOIs(from jsonString: String) throws -> [POIDataModel] {
    guard let data = jsonString.data(using: .utf8) else {
      throw POIParsingError.invalidStringEncoding
    }
    let decoder = JSONDecoder()
    return try decoder.decode([POIDataModel].self, from: data)
  }
}

