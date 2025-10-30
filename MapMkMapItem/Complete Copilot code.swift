//
//  Untitled.swift
//  MapMkMapItem
//
//  Created by Ron Lemire on 10/29/25.
//

/*
 Today
 i have a swiftui app that creates a list of MKMapItem. When I select one of them I want to place that MkMapItem into a Map in another view. Can you give me example code of displaying a MKMapItem in a view?
 Certainly! To display an MKMapItem in a Map view in SwiftUI, you can use the Map view from MapKit and bind it to a MKCoordinateRegion centered on the selected MKMapItem. Here's a simple example to illustrate how you might do this:
 ✅ Step-by-step SwiftUI Example
 swift
 import SwiftUI
 import MapKit

 struct MapItemView: View {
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
         Map(coordinateRegion: $region, annotationItems: [mapItem]) { item in
             MapMarker(coordinate: item.placemark.coordinate, tint: .blue)
         }
         .edgesIgnoringSafeArea(.all)
         .navigationTitle(mapItem.name ?? "Location")
     }
 }
 🔁 How to Use It
 In your list view, when a user taps on a MKMapItem, you can navigate to this MapItemView:
 swift
 NavigationLink(destination: MapItemView(mapItem: selectedItem)) {
     Text(selectedItem.name ?? "Unknown Place")
 }
 🧠 Notes
 This example uses MapMarker to show a pin on the map.
 You can customize the annotation with MapAnnotation if you want more control.
 Make sure your app has location permissions if needed.
 Would you like an example that includes the list and navigation too?
 yes and MapAnnotations
 Perfect! Here's a complete SwiftUI example that shows:
 A list of MKMapItems.
 Navigation to a detail view when one is selected.
 A Map view that uses MapAnnotation to display a custom pin with a label.
 🧭 Full SwiftUI Example with MapAnnotation
 swift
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
         request.naturalLanguageQuery = "Coffee"
         request.region = MKCoordinateRegion(
             center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194), // San Francisco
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
         Map(coordinateRegion: $region, annotationItems: [mapItem]) { item in
             MapAnnotation(coordinate: item.placemark.coordinate) {
                 VStack {
                     Image(systemName: "mappin.circle.fill")
                         .font(.title)
                         .foregroundColor(.red)
                     Text(item.name ?? "")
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
 🧪 What You Get
 A list of nearby coffee shops (you can change the query).
 Tapping a list item shows a map centered on that location.
 A red pin with a label appears using MapAnnotation.
 Would you like to add user location tracking or allow users to add their own pins?
 I'm getting a error in MapItemDetailView in the Map initializer - Initializer 'init(coordinateRegion:interactionModes:showsUserLocation:userTrackingMode:annotationItems:annotationContent:)' requires that 'MKMapItem' conform to 'Identifiable'
 Great catch! The error you're seeing is because SwiftUI's Map view with annotationItems: requires that each item in the array conforms to the Identifiable protocol. Since MKMapItem doesn't conform to Identifiable by default, you need to either:
 ✅ Option 1: Extend MKMapItem to conform to Identifiable
 swift
 extension MKMapItem: Identifiable {
     public var id: UUID {
         return UUID() // or use a stable identifier if available
     }
 }
 ⚠️ Note: Using UUID() generates a new ID each time, which may not be ideal for diffing or animations. If you want a stable ID, you could use something like the item's name and coordinate:
 swift
 extension MKMapItem: Identifiable {
     public var id: String {
         "\(placemark.coordinate.latitude)-\(placemark.coordinate.longitude)-\(name ?? "")"
     }
 }
 ✅ Option 2: Wrap MKMapItem in a custom Identifiable struct
 If you prefer not to extend MKMapItem directly, you can create a wrapper:
 swift
 struct IdentifiableMapItem: Identifiable {
     let id = UUID()
     let item: MKMapItem
 }
 Then use [IdentifiableMapItem] in your Map view.
 🔧 Updated MapItemDetailView with Extension
 Here's how your MapItemDetailView looks after adding the extension:
 swift
 extension MKMapItem: Identifiable {
     public var id: String {
         "\(placemark.coordinate.latitude)-\(placemark.coordinate.longitude)-\(name ?? "")"
     }
 }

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
         Map(coordinateRegion: $region, annotationItems: [mapItem]) { item in
             MapAnnotation(coordinate: item.placemark.coordinate) {
                 VStack {
                     Image(systemName: "mappin.circle.fill")
                         .font(.title)
                         .foregroundColor(.red)
                     Text(item.name ?? "")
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
 Let me know if you'd like to add multiple annotations or show user location on the map too!
 I'm getting a warning in MapItemDetailView -'MapAnnotation' was deprecated in iOS 17.0: Use Annotation along with Map initializers that take a MapContentBuilder instead.
 You're absolutely right — starting in iOS 17, MapAnnotation is deprecated and Apple recommends using the new Map initializer with a MapContentBuilder and Annotation views instead. Here's how you can update your MapItemDetailView to use the new API:
 ✅ Updated MapItemDetailView Using Annotation (iOS 17+)
 swift
 import SwiftUI
 import MapKit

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
 🔍 Key Changes
 Replaced Map(coordinateRegion:annotationItems:) with Map(initialPosition:) and a MapContentBuilder.
 Used Annotation(_:coordinate:content:) instead of MapAnnotation.
 This approach is cleaner and more flexible, and it aligns with SwiftUI’s latest design patterns.
 Let me know if you want to support both iOS 16 and 17 with conditional logic — I can show you how to do that too.
 That cleared those warnings. You've been a great help. Have a nice day!
 You're very welcome — I'm glad everything's working smoothly now! Enjoy building your app, and feel free to drop by anytime if you need more help or inspiration. Wishing you a productive and creative day ahead 🌟
 */
