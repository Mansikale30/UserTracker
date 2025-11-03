//// ViewModels/Admin/UserLocationViewModel.swift
//import Foundation
//import Combine
//import FirebaseFirestore
//import MapKit
//
//struct UserLocation: Identifiable {
//    let id: String
//    let userId: String
//    let latitude: Double
//    let longitude: Double
//    let locationName: String
//    let address: String
//    let timestamp: Date?
//}
//
//final class UserLocationViewModel: ObservableObject {
//    @Published var userLocations: [UserLocation] = []
//    @Published var errorMessage = ""
//    @Published var region = MKCoordinateRegion(
//        center: CLLocationCoordinate2D(latitude: 19.0760, longitude: 72.8777), // Mumbai default
//        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
//    )
//    
//    private let db = Firestore.firestore()
//    private var listener: ListenerRegistration?
//
//    deinit { listener?.remove() }
//
//    func fetchUserLocations(for userId: String) {
//        listener?.remove()
//        listener = db.collection("locations")
//            .whereField("userId", isEqualTo: userId)
//            .order(by: "timestamp", descending: true)
//            .addSnapshotListener { [weak self] snapshot, error in
//                if let error = error {
//                    self?.errorMessage = error.localizedDescription
//                    return
//                }
//                
//                guard let docs = snapshot?.documents else { return }
//                
//                let locations = docs.compactMap { doc -> UserLocation? in
//                    let data = doc.data()
//                    guard let userId = data["userId"] as? String,
//                          let latitude = data["latitude"] as? Double,
//                          let longitude = data["longitude"] as? Double else { return nil }
//                    
//                    let locationName = data["locationName"] as? String ?? ""
//                    let address = data["address"] as? String ?? ""
//                    let timestamp = (data["timestamp"] as? Timestamp)?.dateValue()
//                    
//                    return UserLocation(
//                        id: doc.documentID,
//                        userId: userId,
//                        latitude: latitude,
//                        longitude: longitude,
//                        locationName: locationName,
//                        address: address,
//                        timestamp: timestamp
//                    )
//                }
//                
//                self?.userLocations = locations
//                
//                // Center map on first location if available
//                if let firstLocation = locations.first {
//                    self?.region = MKCoordinateRegion(
//                        center: CLLocationCoordinate2D(
//                            latitude: firstLocation.latitude,
//                            longitude: firstLocation.longitude
//                        ),
//                        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
//                    )
//                }
//            }
//    }
//    
//    func stopListening() {
//        listener?.remove()
//        listener = nil
//    }
//}






// ViewModels/Admin/UserLocationViewModel.swift
import Foundation
import Combine
import FirebaseFirestore
import FirebaseAuth
import MapKit

struct UserLocation: Identifiable {
    let id: String
    let userId: String
    let latitude: Double
    let longitude: Double
    let locationName: String
    let address: String
    let timestamp: Date?
}

final class UserLocationViewModel: ObservableObject {
    @Published var userLocations: [UserLocation] = []
    @Published var errorMessage = ""
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 19.0760, longitude: 72.8777),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?

    deinit {
        listener?.remove()
    }

    func fetchUserLocations(for userId: String) {
        listener?.remove()
        
        listener = db.collection("locations")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] snapshot, error in
                // FIX: Always use DispatchQueue.main.async to avoid "Publishing changes" warning
                DispatchQueue.main.async {
                    if let error = error {
                        self?.errorMessage = error.localizedDescription
                        return
                    }
                    
                    guard let docs = snapshot?.documents else {
                        self?.userLocations = []
                        return
                    }
                    
                    var locations = docs.compactMap { doc -> UserLocation? in
                        let data = doc.data()
                        guard let userId = data["userId"] as? String,
                              let latitude = data["latitude"] as? Double,
                              let longitude = data["longitude"] as? Double else { return nil }
                        
                        let locationName = data["locationName"] as? String ?? ""
                        let address = data["address"] as? String ?? ""
                        let timestamp = (data["timestamp"] as? Timestamp)?.dateValue()
                        
                        return UserLocation(
                            id: doc.documentID,
                            userId: userId,
                            latitude: latitude,
                            longitude: longitude,
                            locationName: locationName,
                            address: address,
                            timestamp: timestamp
                        )
                    }
                    
                    // Sort by timestamp (oldest first for route drawing)
                    locations.sort {
                        ($0.timestamp ?? Date.distantPast) < ($1.timestamp ?? Date.distantPast)
                    }
                    
                    self?.userLocations = locations
                    self?.errorMessage = ""
                    
                    // Center map on first location if available
                    if let firstLocation = locations.first {
                        self?.region = MKCoordinateRegion(
                            center: CLLocationCoordinate2D(
                                latitude: firstLocation.latitude,
                                longitude: firstLocation.longitude
                            ),
                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                        )
                    }
                }
            }
    }
    
    func stopListening() {
        listener?.remove()
        listener = nil
    }
}
