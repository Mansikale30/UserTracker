import SwiftUI

//struct ContentView: View {
//    @StateObject var authVM = AuthViewModel()
//
//    @AppStorage("hasRegistered") var hasRegistered: Bool = false
//
//    var body: some View {
//        NavigationView {
//            if authVM.isLoggedIn {
//                HomeView(authVM: authVM)
//            } else {
//                if hasRegistered {
//                    LoginView(authVM: authVM)
//                } else {
//                    RegisterView(authVM: authVM)
//                }
//            }
//        }
//    }
//}

//#Preview{
//    ContentView()
//}



struct ContentView: View {
    @StateObject var authVM = AuthViewModel()

    var body: some View {
        NavigationView {
            if authVM.isLoggedIn {
                HomeView(authVM: authVM)
            } else {
                LoginView(authVM: authVM)
            }
        }
    }
}
