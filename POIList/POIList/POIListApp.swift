// POIListApp.swift
// POIList
//
// Created by Oleksii Kirizii on 16.08.25.
//


import SwiftUI

@main
struct POIListApp: App {
  
  private var analyticsManager = AnalyticsManager()
  
  private let dataSource = POIDataSource()
  
  var body: some Scene {
    WindowGroup {
      NavigationStack {
        POIListView()
          .environment(dataSource)
          .environment(analyticsManager)
      }
      .overlay(alignment: .topLeading) {
        if analyticsManager.isUITesting {
          Button {
            analyticsManager.checkUITestEvents()
          } label: {
            Text("UI Test Events Check")
              .frame(height: 30)
              .frame(maxWidth: .infinity)
          }
          .buttonStyle(.borderless)
          .accessibilityIdentifier(analyticsManager.uiTestButtonIdentifier)
        }
      }
    }
  }
}
