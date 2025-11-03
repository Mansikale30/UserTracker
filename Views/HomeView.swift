//
//import SwiftUI
//
//struct HomeView: View {
//    @ObservedObject var authVM: AuthViewModel
//    @State private var showProfileSheet = false
//
//    var body: some View {
//        VStack(spacing: 30) {
//            // Top-right profile button
//            HStack {
//                Spacer()
//                Button(action: {
//                    showProfileSheet.toggle()
//                }) {
//                    Image(systemName: authVM.user?.isAdmin == true
//                          ? "person.crop.circle.fill.badge.checkmark"
//                          : "person.crop.circle")
//                        .resizable()
//                        .frame(width: 40, height: 40)
//                        .foregroundColor(.blue)
//                }
//                .padding()
//                .sheet(isPresented: $showProfileSheet) {
//                    ProfileSheetView(authVM: authVM)
//                }
//            }
//
//            Spacer()
//
//            // Welcome message
//            VStack(spacing: 16) {
//                Text("Welcome!")
//                    .font(.title)
//                    .bold()
//                
//                Text(authVM.user?.email ?? "User")
//                    .font(.headline)
//                    .foregroundColor(.secondary)
//                
//                // Show tracking status for non-admin users
//                if authVM.user?.isAdmin == false {
//                    HStack {
//                        Circle()
//                            .fill(Color.green)
//                            .frame(width: 10, height: 10)
//                        Text("Location Tracking Active")
//                            .font(.caption)
//                            .foregroundColor(.green)
//                    }
//                    .padding(.top, 8)
//                }
//            }
//
//            // Admin-only navigation to Admin menu
//            if authVM.user?.isAdmin == true {
//                NavigationLink {
//                    AdminMenuView()
//                } label: {
//                    HStack {
//                        Image(systemName: "person.3.fill")
//                        Text("Admin Panel")
//                    }
//                    .font(.headline)
//                    .foregroundColor(.white)
//                    .padding()
//                    .frame(maxWidth: .infinity)
//                    .background(Color.blue)
//                    .cornerRadius(10)
//                    .padding(.horizontal)
//                }
//            }
//
//            Spacer()
//        }
//        .padding()
//        .navigationTitle("Home")
//        .navigationBarBackButtonHidden(true)
//    }
//}
//
//struct ProfileSheetView: View {
//    @ObservedObject var authVM: AuthViewModel
//    @Environment(\.dismiss) var dismiss
//
//    var body: some View {
//        VStack(spacing: 20) {
//            Image(systemName: authVM.user?.isAdmin == true
//                  ? "person.crop.circle.fill.badge.checkmark"
//                  : "person.crop.circle")
//                .resizable()
//                .frame(width: 100, height: 100)
//                .foregroundColor(authVM.user?.isAdmin == true ? .blue : .gray)
//                .padding(.top, 40)
//
//            Text(authVM.user?.email ?? "No Email")
//                .font(.title2)
//                .padding()
//            
//            if authVM.user?.isAdmin == true {
//                Text("Administrator")
//                    .font(.caption)
//                    .foregroundColor(.blue)
//                    .padding(.horizontal)
//                    .padding(.vertical, 4)
//                    .background(Color.blue.opacity(0.1))
//                    .cornerRadius(8)
//            } else {
//                VStack(spacing: 4) {
//                    HStack {
//                        Circle()
//                            .fill(Color.green)
//                            .frame(width: 8, height: 8)
//                        Text("Location Tracking Active")
//                            .font(.caption)
//                            .foregroundColor(.green)
//                    }
//                    Text("Your location is being tracked for attendance")
//                        .font(.caption2)
//                        .foregroundColor(.secondary)
//                        .multilineTextAlignment(.center)
//                        .padding(.horizontal)
//                }
//                .padding()
//                .background(Color.green.opacity(0.05))
//                .cornerRadius(10)
//                .padding(.horizontal)
//            }
//
//            Button {
//                authVM.logout()
//                dismiss()
//            } label: {
//                HStack {
//                    Image(systemName: "power")
//                    Text("Sign Out")
//                }
//                .foregroundColor(.white)
//                .padding()
//                .frame(maxWidth: .infinity)
//                .background(Color.red)
//                .cornerRadius(10)
//                .padding(.horizontal)
//            }
//
//            Spacer()
//        }
//    }
//}







// Views/HomeView.swift
import SwiftUI

struct HomeView: View {
    @ObservedObject var authVM: AuthViewModel
    @State private var showProfileSheet = false

    var body: some View {
        ZStack {
            // Main content centered
            VStack(spacing: 0) {
                Spacer()
                
                // Centered content
                VStack(spacing: 24) {
                    // Welcome message
                    Text("Welcome!")
                        .font(.system(size: 34, weight: .bold))
                    
                    Text(authVM.user?.email ?? "User")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    // Show tracking status for non-admin users
                    if authVM.user?.isAdmin == false {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 10, height: 10)
                            Text("Location Tracking Active")
                                .font(.callout)
                                .foregroundColor(.green)
                        }
                        .padding(.top, 4)
                    }
                    
                    // Admin Panel button (centered)
                    if authVM.user?.isAdmin == true {
                        NavigationLink {
                            AdminMenuView()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "person.3.fill")
                                    .font(.system(size: 18))
                                Text("Admin Panel")
                                    .font(.headline)
                            }
                            .foregroundColor(.white)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 40)
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                        .padding(.top, 20)
                    }
                }
                
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Profile button - top right
            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        showProfileSheet.toggle()
                    }) {
                        Image(systemName: authVM.user?.isAdmin == true
                              ? "person.crop.circle.fill.badge.checkmark"
                              : "person.crop.circle")
                            .resizable()
                            .frame(width: 32, height: 32)
                            .foregroundColor(.blue)
                    }
                    .padding()
                }
                Spacer()
            }
        }
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showProfileSheet) {
            ProfileSheetView(authVM: authVM)
        }
    }
}

struct ProfileSheetView: View {
    @ObservedObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 24) {
            // Profile icon
            Image(systemName: authVM.user?.isAdmin == true
                  ? "person.crop.circle.fill.badge.checkmark"
                  : "person.crop.circle")
                .resizable()
                .frame(width: 100, height: 100)
                .foregroundColor(authVM.user?.isAdmin == true ? .blue : .gray)
                .padding(.top, 50)

            // Email
            Text(authVM.user?.email ?? "No Email")
                .font(.title3)
                .fontWeight(.medium)
            
            // Role badge
            if authVM.user?.isAdmin == true {
                Text("Administrator")
                    .font(.caption)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
            } else {
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text("Location Tracking Active")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                    Text("Your location is being tracked for attendance")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding(.vertical, 16)
                .padding(.horizontal, 20)
                .background(Color.green.opacity(0.05))
                .cornerRadius(12)
                .padding(.horizontal, 24)
            }
            
            Spacer()

            // Sign out button
            Button {
                authVM.logout()
                dismiss()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "power")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Sign Out")
                        .font(.headline)
                }
                .foregroundColor(.white)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity)
                .background(Color.red)
                .cornerRadius(12)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }
}
