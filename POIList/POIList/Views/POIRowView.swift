import SwiftUI

struct POIRowView: View {
  
  @Environment(AnalyticsManager.self) private var analytics
  
  let poi: POIDataModel

  var body: some View {
    VStack(spacing: 12) {
      HStack(spacing: 12) {
        Image(poi.photo)
          .resizable()
          .scaledToFill()
          .frame(width: 50, height: 50)
          .clipped()
          .cornerRadius(8)
          .accessibilityHidden(true)
        
        VStack(alignment: .leading, spacing: 4) {
          Text(poi.name)
            .font(.headline)
            .lineLimit(2)
          
          Text(poi.address)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
      }
    }
  }
}

#Preview {
  let poiMock = POIDataSource().pois.first!
  POIRowView(poi: poiMock)
}
