


import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

class AuthViewModel: ObservableObject {
    @Published var user: User?
    @Published var isLoggedIn = false
    @Published var errorMessage = ""
    
    private let adminEmail = "onkarvaidya146@gmail.com"
    private let adminPassword = "Onkar@123"
    private let db = Firestore.firestore()
    
    //    func login(email: String, password: String) {
    //        if email == adminEmail && password == adminPassword {
    //            self.user = User(email: email, isAdmin: true)
    //            self.isLoggedIn = true
    //            self.errorMessage = ""
    //            return
    //        }
    //        Auth.auth().signIn(withEmail: email, password: password) { [weak self] res, err in
    //            DispatchQueue.main.async {
    //                if let err = err {
    //                    self?.errorMessage = err.localizedDescription
    //                    self?.isLoggedIn = false
    //                    return
    //                }
    //                let mail = res?.user.email ?? ""
    //                self?.user = User(email: mail, isAdmin: false)
    //                self?.isLoggedIn = true
    //                self?.errorMessage = ""
    //            }
    //        }
    //    }
    
    
    
    
    func login(email: String, password: String) {
        if email == adminEmail && password == adminPassword {
            self.user = User(email: email, isAdmin: true)
            self.isLoggedIn = true
            self.errorMessage = ""
            // Admin doesn't need location tracking
            return
        }
        
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    self?.isLoggedIn = false
                    return
                }
                
                if let userEmail = result?.user.email {
                    self?.user = User(email: userEmail, isAdmin: false)
                    self?.isLoggedIn = true
                    self?.errorMessage = ""
                    
                    // START TRACKING LOCATION FOR REGULAR USERS
                    LocationServices.shared.startTracking()
                }
            }
        }
    }
    
    // CRITICAL: create "users/{uid}" document so Admin can list it
    func register(email: String, password: String, completion: @escaping (Bool) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] res, err in
            guard let self = self else { completion(false); return }
            if let err = err {
                DispatchQueue.main.async { self.errorMessage = err.localizedDescription; completion(false) }
                return
            }
            guard let uid = res?.user.uid else {
                DispatchQueue.main.async { self.errorMessage = "No UID"; completion(false) }
                return
            }
            let data: [String: Any] = [
                "uid": uid,
                "email": email,
                "role": "user",
                "createdAt": FieldValue.serverTimestamp()
            ]
            self.db.collection("users").document(uid).setData(data) { e in
                DispatchQueue.main.async {
                    if let e = e {
                        self.errorMessage = "Save failed: \(e.localizedDescription)"
                        completion(false)
                    } else {
                        self.errorMessage = ""
                        completion(true)
                    }
                }
            }
        }
    }
    
    //    func logout() {
    //        try? Auth.auth().signOut()
    //        user = nil
    //        isLoggedIn = false
    //        errorMessage = ""
    //    }
    //}
    
    
    
    
    
    func logout() {
        // STOP TRACKING LOCATION
        LocationServices.shared.stopTracking()
        
        do {
            try Auth.auth().signOut()
            user = nil
            isLoggedIn = false
            errorMessage = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
