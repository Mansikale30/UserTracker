//
//
//
//import SwiftUI
//
//struct UsersListView: View {
//    @StateObject private var vm = UsersViewModel()
//
//    var body: some View {
//        List {
//            if !vm.errorMessage.isEmpty {
//                Text(vm.errorMessage).foregroundColor(.red)
//            }
//            ForEach(vm.users) { u in
//                HStack {
//                    Image(systemName: "person.crop.circle").foregroundColor(.blue)
//                    VStack(alignment: .leading, spacing: 2) {
//                        Text(u.email).font(.headline)
//                        Text(u.role.capitalized).font(.caption).foregroundColor(.secondary)
//                    }
//                    Spacer()
//                    if let d = u.createdAt {
//                        Text(d.formatted(date: .abbreviated, time: .shortened))
//                            .font(.caption2).foregroundColor(.secondary)
//                    }
//                }
//                .padding(.vertical, 4)
//            }
//        }
//        .navigationTitle("All Users")
//        .onAppear { vm.start()
//        }
//        .onDisappear { vm.stop() }
//    }
//}



// Views/Admin/UsersListView.swift
import SwiftUI

struct UsersListView: View {
    @StateObject private var vm = UsersViewModel()

    var body: some View {
        List {
            if !vm.errorMessage.isEmpty {
                Text(vm.errorMessage).foregroundColor(.red)
            }
            ForEach(vm.users) { u in
                NavigationLink(destination: UserMapView(userEmail: u.email, userId: u.id)) {
                    HStack {
                        Image(systemName: "person.crop.circle").foregroundColor(.blue)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(u.email).font(.headline)
                            Text(u.role.capitalized).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "location.fill")
                            .foregroundColor(.red)
                            .font(.caption)
                        if let d = u.createdAt {
                            Text(d.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2).foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("All Users")
        .onAppear { vm.start() }
        .onDisappear { vm.stop() }
    }
}
