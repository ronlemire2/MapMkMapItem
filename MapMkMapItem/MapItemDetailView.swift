//
//  MapItemDetailView.swift
//  MapMkMapItem
//
//  Created by Ron Lemire on 10/29/25.
//

import SwiftUI
import MapKit

extension MKMapItem: @retroactive Identifiable {
    public var id: String {
        "\(placemark.coordinate.latitude)-\(placemark.coordinate.longitude)-\(name ?? "")"
    }
}

//struct IdentifiableMapItem: Identifiable {
//    let id = UUID()
//    let item: MKMapItem
//}



// MARK: - Detail View with MapAnnotation
struct MapItemDetailView: View {
    let mapItem: MKMapItem

    @State private var region: MKCoordinateRegion

    init(mapItem: MKMapItem) {
        self.mapItem = mapItem
        let coordinate = mapItem.placemark.coordinate
        _region = State(initialValue: MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        ))
    }

    var body: some View {
        Map(initialPosition: .region(region)) {
            Annotation(mapItem.name ?? "Location", coordinate: mapItem.placemark.coordinate) {
                VStack {
                    Image(systemName: "mappin.circle.fill")
                        .font(.title)
                        .foregroundColor(.red)
                    Text(mapItem.name ?? "")
                        .font(.caption)
                        .padding(4)
                        .background(Color.white.opacity(0.8))
                        .cornerRadius(5)
                }
            }
        }
        .edgesIgnoringSafeArea(.all)
        .navigationTitle(mapItem.name ?? "Location")
    }
}
//
//#Preview {
//    MapItemDetailView()
//}
