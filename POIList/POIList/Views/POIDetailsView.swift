//
//  POIBottomSheetView.swift
//  POIList
//
//  Created by Oleksii on 30.09.25.
//

import SwiftUI
import MapKit

struct POIDetailsView: View {

  @Environment(AnalyticsManager.self) private var analytics

  let poi: POIDataModel

  @State private var camera: MapCameraPosition

  @State private var isFavorite: Bool = false

  init(poi: POIDataModel) {
      self.poi = poi
      _camera = State(initialValue:
          .region(MKCoordinateRegion(center: Self.coordinate(of: poi),
                                     latitudinalMeters: 800,
                                     longitudinalMeters: 800))
      )
  }

  var body: some View {
    VStack {
      Map(position: $camera) {
        Marker(poi.name,
               coordinate: Self.coordinate(of: poi))
      }
      VStack(spacing: 12) {
        HStack(spacing: 12) {
          Image(poi.photo)
            .resizable()
            .scaledToFill()
            .frame(width: 100, height: 100)
            .clipped()
            .cornerRadius(8)
            .accessibilityHidden(true)

          VStack(alignment: .leading, spacing: 4) {
            Text(poi.name)
              .font(.title2.weight(.bold))
              .lineLimit(2)

            Text(poi.address)
              .fixedSize(horizontal: false, vertical: true)
              .font(.footnote)
              .foregroundStyle(.secondary)

            Button {
              isFavorite.toggle()
              analytics.trackEvent(AddToFavoritesEvent(id: poi.id))
            } label: {
              Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundColor(.blue)
                .font(.title)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .accessibilityLabel("Add to favorites")
          }

          Spacer()
        }

        Text(poi.description)
          .font(.body)
          .fixedSize(horizontal: false, vertical: true)
          .accessibilityIdentifier(poi.name + " description")
          .onAppear {
            analytics.trackEvent(ShowPOIDescriptionEvent(id: poi.id))
          }
      }
      .padding(16)
    }
//    .onAppear {
//      analytics.trackEvent(OpenScreenEvent(screen: .poiDetails))
//    }
  }
}

private extension POIDetailsView {
  static func coordinate(of poi: POIDataModel) -> CLLocationCoordinate2D {
    CLLocationCoordinate2D(latitude: poi.latitude, longitude: poi.longitude)
  }
}

#Preview {
  let poiMock = POIDataSource().pois.first!
  POIBottomSheetView(poi: poiMock)
}
