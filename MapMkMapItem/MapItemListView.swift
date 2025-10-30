//
//  MapItemListView.swift
//  MapMkMapItem
//
//  Created by Ron Lemire on 10/29/25.
//

import SwiftUI
import MapKit

// MARK: - Main View with List of Map Items
struct MapItemListView: View {
    @State private var mapItems: [MKMapItem] = []

    var body: some View {
        NavigationView {
            List(mapItems, id: \.self) { item in
                NavigationLink(destination: MapItemDetailView(mapItem: item)) {
                    VStack(alignment: .leading) {
                        Text(item.name ?? "Unknown Place")
                            .font(.headline)
                        Text(item.placemark.title ?? "")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Places")
            .onAppear {
                searchNearby()
            }
        }
    }

    // Sample search for nearby coffee shops
    private func searchNearby() {
        let request = MKLocalSearch.Request()
        //request.naturalLanguageQuery = "Coffee"
        request.naturalLanguageQuery = "Grocery"
        request.region = MKCoordinateRegion(
            //center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194), // San Francisco
            center: CLLocationCoordinate2D(latitude: 41.781568, longitude: -124.1637397), // Elk Creek Rd
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )

        let search = MKLocalSearch(request: request)
        search.start { response, error in
            if let items = response?.mapItems {
                self.mapItems = items
            }
        }
    }
}




#Preview {
    MapItemListView()
}
