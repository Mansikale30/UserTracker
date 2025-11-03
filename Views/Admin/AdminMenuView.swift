//import SwiftUI
//
//struct AdminMenuView: View {
//    var body: some View {
//        List {
//            NavigationLink(destination: UsersListView()) {
//                HStack {
//                    Image(systemName: "person.3.fill")
//                        .foregroundColor(.blue)
//                    Text("Users")
//                }
//            }
//        }
//        .navigationTitle("Admin")
//    }
//}





// Views/Admin/AdminMenuView.swift
import SwiftUI

struct AdminMenuView: View {
    var body: some View {
        List {
            NavigationLink {
                UsersListView()
            } label: {
                HStack {
                    Image(systemName: "person.3.fill").foregroundColor(.blue)
                    Text("Users")
                }
            }
        }
        .navigationTitle("Admin")
    }
}
