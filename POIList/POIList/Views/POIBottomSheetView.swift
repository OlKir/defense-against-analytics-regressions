//
//  POIBottomSheetView.swift
//  POIList
//
//  Created by Oleksii on 30.09.25.
//

import SwiftUI

struct POIBottomSheetView: View {

  @Environment(AnalyticsManager.self) private var analytics

  let poi: POIDataModel

  @State private var isFavorite: Bool = false

  var body: some View {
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

          Spacer()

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
    }
    .padding(16)
    .padding(.top, 32)
  }
}

#Preview {
  let poiMock = POIDataSource().pois.first!
  POIBottomSheetView(poi: poiMock)
}
