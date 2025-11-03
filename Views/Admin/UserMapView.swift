//// Views/Admin/UserMapView.swift
//import SwiftUI
//import MapKit
//
//struct UserMapView: View {
//    let userEmail: String
//    let userId: String
//    @StateObject private var vm = UserLocationViewModel()
//    @State private var selectedLocation: UserLocation?
//    
//    var body: some View {
//        VStack {
//            Map(coordinateRegion: $vm.region, annotationItems: vm.userLocations) { location in
//                MapAnnotation(coordinate: CLLocationCoordinate2D(
//                    latitude: location.latitude,
//                    longitude: location.longitude
//                )) {
//                    Button(action: {
//                        selectedLocation = location
//                    }) {
//                        Image(systemName: "mappin.circle.fill")
//                            .foregroundColor(.red)
//                            .background(Color.white)
//                            .clipShape(Circle())
//                            .scaleEffect(1.5)
//                    }
//                }
//            }
//            
//            // Display coordinates at bottom
//            if let firstLocation = vm.userLocations.first {
//                VStack(spacing: 8) {
//                    Text("Latest Location")
//                        .font(.headline)
//                    
//                    HStack {
//                        Text("Latitude: \(firstLocation.latitude, specifier: "%.6f")")
//                        Spacer()
//                        Text("Longitude: \(firstLocation.longitude, specifier: "%.6f")")
//                    }
//                    .font(.caption)
//                    .padding(.horizontal)
//                    
//                    if !firstLocation.locationName.isEmpty {
//                        Text(firstLocation.locationName)
//                            .font(.subheadline)
//                            .foregroundColor(.secondary)
//                    }
//                }
//                .padding()
//                .background(Color.gray.opacity(0.1))
//                .cornerRadius(10)
//                .padding()
//            }
//            
//            if !vm.errorMessage.isEmpty {
//                Text(vm.errorMessage)
//                    .foregroundColor(.red)
//                    .padding()
//            }
//        }
//        .navigationTitle("\(userEmail)'s Locations")
//        .navigationBarTitleDisplayMode(.inline)
//        .onAppear {
//            vm.fetchUserLocations(for: userId)
//        }
//        .onDisappear {
//            vm.stopListening()
//        }
//        .sheet(item: $selectedLocation) { location in
//            LocationDetailSheet(location: location)
//        }
//    }
//}
//
//struct LocationDetailSheet: View {
//    let location: UserLocation
//    @Environment(\.dismiss) var dismiss
//    
//    var body: some View {
//        VStack(spacing: 20) {
//            Text("Location Details")
//                .font(.title2)
//                .bold()
//            
//            VStack(alignment: .leading, spacing: 10) {
//                Text("Name: \(location.locationName)")
//                Text("Address: \(location.address)")
//                Text("Coordinates: \(location.latitude, specifier: "%.6f"), \(location.longitude, specifier: "%.6f")")
//                
//                if let timestamp = location.timestamp {
//                    Text("Recorded: \(timestamp.formatted())")
//                }
//            }
//            .padding()
//            
//            Button("Close") {
//                dismiss()
//            }
//            .padding()
//            .background(Color.blue)
//            .foregroundColor(.white)
//            .cornerRadius(8)
//        }
//        .padding()
//    }
//}






// Views/Admin/UserMapView.swift
import SwiftUI
import MapKit

struct UserMapView: View {
    let userEmail: String
    let userId: String
    @StateObject private var vm = UserLocationViewModel()
    @State private var selectedLocation: UserLocation?
    
    var body: some View {
        ZStack {
            MapViewWithRoute(
                region: $vm.region,
                locations: vm.userLocations
            ) { location in
                selectedLocation = location
            }
            
            VStack {
                Spacer()
                
                // Bottom info card
                if let firstLocation = vm.userLocations.first {
                    VStack(spacing: 12) {
                        Text("Today's Route")
                            .font(.headline)
                            .bold()
                        
                        HStack(spacing: 20) {
                            VStack {
                                Text("\(vm.userLocations.count)")
                                    .font(.title)
                                    .bold()
                                Text("Locations")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Divider().frame(height: 40)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Latest: \(firstLocation.locationName)")
                                    .font(.subheadline)
                                    .lineLimit(1)
                                Text("Lat: \(firstLocation.latitude, specifier: "%.4f")")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                Text("Lng: \(firstLocation.longitude, specifier: "%.4f")")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
                    .shadow(radius: 5)
                    .padding()
                }
            }
        }
        .navigationTitle("\(userEmail)'s Route")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            vm.fetchUserLocations(for: userId)
        }
        .onDisappear {
            vm.stopListening()
        }
        .sheet(item: $selectedLocation) { location in
            LocationDetailSheet(location: location)
        }
    }
}

// MapView with route polyline
struct MapViewWithRoute: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    let locations: [UserLocation]
    let onLocationTapped: (UserLocation) -> Void
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        mapView.setRegion(region, animated: true)
        
        // Remove old annotations and overlays
        mapView.removeAnnotations(mapView.annotations)
        mapView.removeOverlays(mapView.overlays)
        
        guard !locations.isEmpty else { return }
        
        // Add red pin annotations
        let annotations = locations.map { location -> LocationAnnotation in
            let annotation = LocationAnnotation()
            annotation.coordinate = CLLocationCoordinate2D(
                latitude: location.latitude,
                longitude: location.longitude
            )
            annotation.title = location.locationName
            annotation.subtitle = location.timestamp?.formatted() ?? ""
            annotation.userLocation = location
            return annotation
        }
        mapView.addAnnotations(annotations)
        
        // Draw blue line connecting all locations
        if locations.count > 1 {
            let coordinates = locations.map {
                CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
            }
            let polyline = MKPolyline(coordinates: coordinates, count: coordinates.count)
            mapView.addOverlay(polyline)
        }
        
        // Fit map to show all locations
        if let first = locations.first {
            let allCoordinates = locations.map { $0.coordinate }
            fitMapToCoordinates(mapView: mapView, coordinates: allCoordinates)
        }
    }
    
    private func fitMapToCoordinates(mapView: MKMapView, coordinates: [CLLocationCoordinate2D]) {
        guard !coordinates.isEmpty else { return }
        
        var minLat = coordinates[0].latitude
        var maxLat = coordinates[0].latitude
        var minLon = coordinates[0].longitude
        var maxLon = coordinates[0].longitude
        
        for coord in coordinates {
            minLat = min(minLat, coord.latitude)
            maxLat = max(maxLat, coord.latitude)
            minLon = min(minLon, coord.longitude)
            maxLon = max(maxLon, coord.longitude)
        }
        
        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )
        
        let span = MKCoordinateSpan(
            latitudeDelta: (maxLat - minLat) * 1.5,
            longitudeDelta: (maxLon - minLon) * 1.5
        )
        
        mapView.setRegion(MKCoordinateRegion(center: center, span: span), animated: true)
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: MapViewWithRoute
        
        init(_ parent: MapViewWithRoute) {
            self.parent = parent
        }
        
        func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
            if let locationAnnotation = view.annotation as? LocationAnnotation,
               let userLocation = locationAnnotation.userLocation {
                parent.onLocationTapped(userLocation)
            }
        }
        
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            let identifier = "LocationPin"
            
            var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKPinAnnotationView
            
            if annotationView == nil {
                annotationView = MKPinAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                annotationView?.canShowCallout = true
                annotationView?.pinTintColor = .red // Red pins
            } else {
                annotationView?.annotation = annotation
            }
            
            return annotationView
        }
        
        // Draw blue line connecting locations
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = .systemBlue // Blue line
                renderer.lineWidth = 4
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}

extension UserLocation {
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

class LocationAnnotation: NSObject, MKAnnotation {
    var coordinate: CLLocationCoordinate2D = CLLocationCoordinate2D()
    var title: String?
    var subtitle: String?
    var userLocation: UserLocation?
}

struct LocationDetailSheet: View {
    let location: UserLocation
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Location Details")
                .font(.title2)
                .bold()
            
            VStack(alignment: .leading, spacing: 10) {
                Text("📍 \(location.locationName)")
                    .font(.headline)
                Text("🏠 \(location.address)")
                    .font(.subheadline)
                Text("📐 \(location.latitude, specifier: "%.6f"), \(location.longitude, specifier: "%.6f")")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if let timestamp = location.timestamp {
                    Text("🕐 \(timestamp.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            
            Button("Close") {
                dismiss()
            }
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
        }
        .padding()
    }
}
