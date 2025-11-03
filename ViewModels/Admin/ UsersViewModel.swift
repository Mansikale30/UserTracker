//import Foundation
//import Combine
//import FirebaseFirestore
//
//struct AppUser: Identifiable, Equatable {
//    let id: String
//    let email: String
//    let role: String
//    let createdAt: Date?
//}
//
//final class UsersViewModel: ObservableObject {
//    @Published var users: [AppUser] = []
//    @Published var errorMessage = ""
//    private let db = Firestore.firestore()
//    private var listener: ListenerRegistration?
//
//    deinit {
//        listener?.remove()
//    }
//
//    func startListening() {
//        // Remove old listener if any
//        listener?.remove()
//
//        listener = db.collection("users")
//            .order(by: "createdAt", descending: true)
//            .addSnapshotListener { [weak self] snapshot, error in
//                if let error = error {
//                    self?.errorMessage = error.localizedDescription
//                    self?.users = []
//                    return
//                }
//                guard let docs = snapshot?.documents else {
//                    self?.users = []
//                    self?.errorMessage = ""
//                    return
//                }
//                let mapped: [AppUser] = docs.map { d in
//                    let data = d.data()
//                    let email = data["email"] as? String ?? ""
//                    let role = data["role"] as? String ?? "user"
//                    let ts = data["createdAt"] as? Timestamp
//                    return AppUser(id: d.documentID, email: email, role: role, createdAt: ts?.dateValue())
//                }
//                self?.users = mapped
//                self?.errorMessage = ""
//            }
//    }
//
//    func stopListening() {
//        listener?.remove()
//        listener = nil
//    }
//}





// ViewModels/Admin/UsersViewModel.swift
//import Foundation
//import Combine
//import FirebaseFirestore
//
//struct AppUser: Identifiable {
//    let id: String
//    let email: String
//    let role: String
//    let createdAt: Date?
//}
//
//final class UsersViewModel: ObservableObject {
//    @Published var users: [AppUser] = []
//    @Published var errorMessage = ""
//    private let db = Firestore.firestore()
//    private var listener: ListenerRegistration?
//
//    deinit { listener?.remove() }
//
//    func start() {
//        listener?.remove()
//        listener = db.collection("users")
//            .order(by: "createdAt", descending: true)
//            .addSnapshotListener { [weak self] snap, err in
//                if let err = err {
//                    self?.errorMessage = err.localizedDescription
//                    self?.users = []
//                    return
//                }
//                guard let docs = snap?.documents else {
//                    self?.users = []
//                    self?.errorMessage = ""
//                    return
//                }
//                self?.users = docs.map { d in
//                    let data = d.data()
//                    let email = data["email"] as? String ?? ""
//                    let role = data["role"] as? String ?? "user"
//                    let ts = data["createdAt"] as? Timestamp
//                    return AppUser(id: d.documentID, email: email, role: role, createdAt: ts?.dateValue())
//                }
//                self?.errorMessage = ""
//            }
//    }
//
//    func stop() {
//        listener?.remove()
//        listener = nil
//    }
//}


//// ViewModels/Admin/UsersViewModel.swift
//import Foundation
//import Combine
//import FirebaseFirestore
//
//struct AppUser: Identifiable {
//    let id: String
//    let email: String
//    let role: String
//    let createdAt: Date?
//}
//
//final class UsersViewModel: ObservableObject {
//    @Published var users: [AppUser] = []
//    @Published var errorMessage = ""
//
//    private let db = Firestore.firestore()
//    private var listener: ListenerRegistration?
//
//    deinit { listener?.remove() }
//
//    func start() {
//        listener?.remove()
//        listener = db.collection("users")
//            .order(by: "createdAt", descending: true)
//            .addSnapshotListener { [weak self] snapshot, error in
//                if let error = error {
//                    self?.errorMessage = error.localizedDescription
//                    self?.users = []
//                    return
//                }
//                let items: [AppUser] = snapshot?.documents.map { d in
//                    let data = d.data()
//                    let email = data["email"] as? String ?? ""
//                    let role = data["role"] as? String ?? "user"
//                    let ts = data["createdAt"] as? Timestamp
//                    return AppUser(id: d.documentID, email: email, role: role, createdAt: ts?.dateValue())
//                } ?? []
//                self?.users = items
//                self?.errorMessage = ""
//            }
//    }
//
//    func stop() {
//        listener?.remove()
//        listener = nil
//    }
//}



//
//import Foundation
//import FirebaseFirestore
//
//struct AppUser: Identifiable {
//    let id: String
//    let email: String
//    let role: String
//    let createdAt: Date?
//}
//
//final class UsersViewModel: ObservableObject {
//    @Published var users: [AppUser] = []
//    @Published var errorMessage = ""
//
//    private let db = Firestore.firestore()
//    private var listener: ListenerRegistration?
//
//    deinit { listener?.remove() }
//
//    func start() {
//        listener?.remove()
//        listener = db.collection("users")
//            .order(by: "createdAt", descending: true)
//            .addSnapshotListener { [weak self] snap, err in
//                if let err = err {
//                    self?.errorMessage = err.localizedDescription
//                    self?.users = []
//                    return
//                }
//                guard let docs = snap?.documents else {
//                    self?.users = []
//                    self?.errorMessage = ""
//                    return
//                }
//                self?.users = docs.map { d in
//                    let v = d.data()
//                    let email = v["email"] as? String ?? ""
//                    let role = v["role"] as? String ?? "user"
//                    let ts = v["createdAt"] as? Timestamp
//                    return AppUser(id: d.documentID, email: email, role: role, createdAt: ts?.dateValue())
//                }
//            }
//    }
//
//    func stop() {
//        listener?.remove()
//        listener = nil
//    }
//}


//
//import Foundation
//import Combine
//import FirebaseFirestore
//
//struct AppUser: Identifiable {
//    let id: String
//    let email: String
//    let role: String
//    let createdAt: Date?
//}
//
//final class UsersViewModel: ObservableObject {   // <- conforms here
//    @Published var users: [AppUser] = []         // <- @Published properties
//    @Published var errorMessage = ""
//
//    private let db = Firestore.firestore()
//    private var listener: ListenerRegistration?
//
//    deinit { listener?.remove() }
//
//    func start() {
//        listener?.remove()
//        listener = db.collection("users")
//            .order(by: "createdAt", descending: true)
//            .addSnapshotListener { [weak self] snap, err in
//                if let err = err {
//                    self?.errorMessage = err.localizedDescription
//                    self?.users = []
//                    return
//                }
//                guard let docs = snap?.documents else {
//                    self?.users = []
//                    self?.errorMessage = ""
//                    return
//                }
//                self?.users = docs.map { d in
//                    let v = d.data()
//                    let email = v["email"] as? String ?? ""
//                    let role = v["role"] as? String ?? "user"
//                    let ts = v["createdAt"] as? Timestamp
//                    return AppUser(id: d.documentID, email: email, role: role, createdAt: ts?.dateValue())
//                }
//            }
//    }
//
//    func stop() {
//        listener?.remove()
//        listener = nil
//    }
//}

//
import Foundation
import Combine
import FirebaseFirestore

struct AppUser: Identifiable {
    let id: String
    let email: String
    let role: String
    let createdAt: Date?
}

final class UsersViewModel: ObservableObject {
    @Published var users: [AppUser] = []
    @Published var errorMessage = ""
    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?

    deinit { listener?.remove() }

    func start() {
        listener?.remove()
        listener = db.collection("users")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { [weak self] snap, err in
                if let err = err {
                    self?.errorMessage = err.localizedDescription
                    self?.users = []
                    return
                }
                guard let docs = snap?.documents else {
                    self?.users = []
                    self?.errorMessage = ""
                    return
                }
                self?.users = docs.map { d in
                    let v = d.data()
                    let email = v["email"] as? String ?? ""
                    let role = v["role"] as? String ?? "user"
                    let ts = v["createdAt"] as? Timestamp
                    return AppUser(id: d.documentID, email: email, role: role, createdAt: ts?.dateValue())
                }
            }
    }

    func stop() {
        listener?.remove()
        listener = nil
    }
}


//
//import Foundation
//import Combine
//import FirebaseFirestore
//import FirebaseAuth
//
//struct AppUser: Identifiable {
//    let id: String
//    let email: String
//    let role: String
//    let createdAt: Date?
//}
//
//final class UsersViewModel: ObservableObject {
//    @Published var users: [AppUser] = []
//    @Published var errorMessage = ""
//
//    private let db = Firestore.firestore()
//    private var listener: ListenerRegistration?
//
//    deinit { listener?.remove() }
//
//    func start() {
//        // Check authentication first
//        guard let currentUser = Auth.auth().currentUser else {
//            errorMessage = "User not authenticated"
//            return
//        }
//        
//        print("Current user: \(currentUser.email ?? "No email")")
//        
//        listener?.remove()
//        listener = db.collection("users")
//            .order(by: "createdAt", descending: true)
//            .addSnapshotListener { [weak self] snapshot, error in
//                if let error = error {
//                    print("Firestore error: \(error.localizedDescription)")
//                    DispatchQueue.main.async {
//                        self?.errorMessage = error.localizedDescription
//                        self?.users = []
//                    }
//                    return
//                }
//                
//                guard let docs = snapshot?.documents else {
//                    print("No documents found")
//                    DispatchQueue.main.async {
//                        self?.users = []
//                        self?.errorMessage = ""
//                    }
//                    return
//                }
//                
//                print("Found \(docs.count) user documents")
//                
//                let mappedUsers = docs.compactMap { doc -> AppUser? in
//                    let data = doc.data()
//                    let email = data["email"] as? String ?? ""
//                    let role = data["role"] as? String ?? "user"
//                    let ts = data["createdAt"] as? Timestamp
//                    
//                    if !email.isEmpty {
//                        return AppUser(
//                            id: doc.documentID,
//                            email: email,
//                            role: role,
//                            createdAt: ts?.dateValue()
//                        )
//                    }
//                    return nil
//                }
//                
//                DispatchQueue.main.async {
//                    self?.users = mappedUsers
//                    self?.errorMessage = ""
//                    print("Updated users list with \(mappedUsers.count) users")
//                }
//            }
//    }
//
//    func stop() {
//        listener?.remove()
//        listener = nil
//    }
//}
