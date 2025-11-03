//
//
//import Foundation
//import CoreLocation
//import FirebaseFirestore
//import FirebaseAuth
//
//final class LocationServices: NSObject, CLLocationManagerDelegate {
//    static let shared = LocationServices()
//    var locationManager = CLLocationManager()
//    private let db = Firestore.firestore()
//    
//    private override init() {
//        super.init()
//    }
//    
//    func accessLocation(){
//        locationManager.delegate = self
//        locationManager.desiredAccuracy = .greatestFiniteMagnitude
//        locationManager.requestWhenInUseAuthorization()
//        locationManager.startUpdatingLocation()
//    }
//    
//    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
//        guard let location = locations.last else { return }
//        print("Locations", location)
//        getLocationName(location: location)
//    }
//    
//    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
//        print("Location error:", error.localizedDescription)
//    }
//    
//    func getLocationName(location: CLLocation) {
//        let geocoder = CLGeocoder()
//        geocoder.reverseGeocodeLocation(location) { [weak self] (placemarks, error) in
//            if let error = error {
//                print("Reverse geocoding failed:", error.localizedDescription)
//                return
//            }
//            
//            guard let placemark = placemarks?.first else {
//                print("No placemarks found.")
//                return
//            }
//            
//            // Extract location details
//            let name = placemark.name ?? ""
//            let thoroughfare = placemark.thoroughfare ?? ""
//            let subThoroughfare = placemark.subThoroughfare ?? ""
//            let locality = placemark.locality ?? ""
//            let administrativeArea = placemark.administrativeArea ?? ""
//            let postalCode = placemark.postalCode ?? ""
//            let country = placemark.country ?? ""
//            
//            let fullAddress = "\(subThoroughfare) \(thoroughfare), \(locality), \(administrativeArea) \(postalCode), \(country)"
//            
//            print("Location Name: \(name)")
//            print("Address: \(fullAddress)")
//            
//            // Save to Firebase
//            self?.saveLocationToFirebase(
//                location: location,
//                locationName: name,
//                address: fullAddress
//            )
//        }
//    }
//    
//    // Save location data to Firestore
//    private func saveLocationToFirebase(location: CLLocation, locationName: String, address: String) {
//        guard let userId = Auth.auth().currentUser?.uid else {
//            print("User not authenticated")
//            return
//        }
//        
//        let locationData: [String: Any] = [
//            "userId": userId,
//            "latitude": location.coordinate.latitude,
//            "longitude": location.coordinate.longitude,
//            "locationName": locationName,
//            "address": address,
//            "timestamp": FieldValue.serverTimestamp(),
//            "accuracy": location.horizontalAccuracy
//        ]
//        
//        // Add to locations collection
//        db.collection("locations").addDocument(data: locationData) { error in
//            if let error = error {
//                print("Error saving location:", error.localizedDescription)
//            } else {
//                print("Location saved successfully to Firebase!")
//            }
//        }
//    }
//}




// LocationServices/LocationServices.swift
import Foundation
import CoreLocation
import FirebaseFirestore
import FirebaseAuth

final class LocationServices: NSObject, CLLocationManagerDelegate {
    static let shared = LocationServices()
    var locationManager = CLLocationManager()
    private let db = Firestore.firestore()
    
    private var isTracking = false
    private var lastSavedLocation: CLLocation?
    private let minimumDistance: Double = 50.0 // Save location every 50 meters
    
    private override init() {
        super.init()
        setupLocationManager()
    }
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 50 // Update every 50 meters
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false
    }
    
    // Start tracking when user logs in
    func startTracking() {
        guard !isTracking else { return }
        isTracking = true
        locationManager.requestWhenInUseAuthorization()
        locationManager.requestAlwaysAuthorization()
        locationManager.startUpdatingLocation()
        print("✅ Location tracking started")
    }
    
    // Stop tracking when user logs out
    func stopTracking() {
        guard isTracking else { return }
        isTracking = false
        locationManager.stopUpdatingLocation()
        lastSavedLocation = nil
        print("🛑 Location tracking stopped")
    }
    
    // CLLocationManagerDelegate methods
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last, isTracking else { return }
        
        // Check if user moved enough distance to save new location
        if shouldSaveLocation(location) {
            saveLocationToFirebase(location)
        }
    }
    
    private func shouldSaveLocation(_ newLocation: CLLocation) -> Bool {
        // Always save first location
        guard let lastLocation = lastSavedLocation else {
            return true
        }
        
        // Save if user moved more than minimumDistance
        let distance = newLocation.distance(from: lastLocation)
        return distance >= minimumDistance
    }
    
    private func saveLocationToFirebase(_ location: CLLocation) {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("❌ User not authenticated")
            return
        }
        
        // Reverse geocode to get place name
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { [weak self] (placemarks, error) in
            let placemark = placemarks?.first
            let locationName = placemark?.name ?? "Unknown Location"
            let address = self?.formatAddress(from: placemark) ?? "Unknown Address"
            
            let locationData: [String: Any] = [
                "userId": userId,
                "latitude": location.coordinate.latitude,
                "longitude": location.coordinate.longitude,
                "locationName": locationName,
                "address": address,
                "timestamp": FieldValue.serverTimestamp(),
                "accuracy": location.horizontalAccuracy,
                "speed": location.speed >= 0 ? location.speed : 0
            ]
            
            // Save to Firestore
            self?.db.collection("locations").addDocument(data: locationData) { error in
                if let error = error {
                    print("❌ Error saving location: \(error.localizedDescription)")
                } else {
                    print("✅ Location saved: \(locationName)")
                    self?.lastSavedLocation = location
                }
            }
        }
    }
    
    private func formatAddress(from placemark: CLPlacemark?) -> String {
        guard let placemark = placemark else { return "" }
        
        let components = [
            placemark.subThoroughfare,
            placemark.thoroughfare,
            placemark.locality,
            placemark.administrativeArea,
            placemark.postalCode,
            placemark.country
        ]
        
        return components
            .compactMap { $0 }
            .joined(separator: ", ")
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ Location error: \(error.localizedDescription)")
    }
}
