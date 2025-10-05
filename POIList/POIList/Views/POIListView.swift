// POIListView.swift
// POIList
//
// Created by Oleksii Kirizii on 16.08.25.
//


import SwiftUI

struct POIListView: View {
  
  @Environment(POIDataSource.self) private var dataSource
  @Environment(AnalyticsManager.self) private var analytics
  
  @State private var selectedPOIID: Int?
  @State private var selectedDetent: PresentationDetent = .fraction(0.33)

  var body: some View {
    NavigationStack {
      List {
        ForEach(dataSource.pois, id: \.id) { entry in
          Button  {
            if selectedPOIID == entry.id {
              selectedPOIID = nil
            } else {
              selectedPOIID = entry.id
              analytics.trackEvent(ShowPOIDescriptionEvent(id: entry.id))
            }
          } label: {
            POIRowView(poi: entry)
          }
          .buttonStyle(.plain)
          .accessibilityIdentifier(entry.name)
        }
      }
      .accessibilityLabel("List of attractions")
      .onAppear {
        analytics.trackEvent(OpenScreenEvent(screen: .poiList))
      }
      .sheet(isPresented: Binding(
        get: { selectedPOIID != nil },
        set: { presented in if !presented { selectedPOIID = nil } }
      )) {
        if let selectedPOIID,
           let poi = dataSource.pois.first(where: { $0.id == selectedPOIID }) {
          POIBottomSheetView(poi: poi)
            .presentationDetents([.fraction(0.33)], selection: $selectedDetent)
            .presentationDragIndicator(.visible)
            .presentationBackgroundInteraction(.enabled)
        }
      }
    }
  }
}

#Preview {
  let dataSource = POIDataSource()
  POIListView()
    .environment(dataSource)
}
