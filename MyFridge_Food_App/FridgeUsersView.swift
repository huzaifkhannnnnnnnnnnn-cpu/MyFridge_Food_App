//
//  FridgeUsersView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 16/04/2026.
//

import SwiftUI

struct FridgeUsersView: View {
    
    let fridgeId: Int
    
    @State private var fridgeData: [String: Any]? = nil
    @State private var users: [[String: Any]] = []
    @State private var loading = true
    
    var body: some View {
        
        NavigationView {
            ZStack {
                
                Color(.systemGray6).ignoresSafeArea()
                
                if loading {
                    ProgressView()
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            
                            // 🔹 FRIDGE CARD
                            if let fridge = fridgeData {
                                VStack(alignment: .leading, spacing: 8) {
                                    
                                    HStack {
                                        Image(systemName: "refrigerator")
                                            .font(.system(size: 40))
                                            .foregroundColor(.white)
                                        
                                        VStack(alignment: .leading) {
                                            
                                            Text(fridge["Fridge_Name"] as? String ?? "Unknown")
                                                .font(.headline)
                                                .foregroundColor(.white)
                                            
                                            Text("\((fridge["Rating"] as? Int ?? 0)) / 5")
                                                .foregroundColor(.white.opacity(0.9))
                                        }
                                        
                                        Spacer()
                                    }
                                }
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [Color.green.opacity(0.7), Color.green],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .cornerRadius(20)
                                .padding(.horizontal)
                            }
                            
                            
                            // 🔹 USERS LIST
                            ForEach(users.indices, id: \.self) { index in
                                let user = users[index]
                                
                                HStack {
                                    
                                    VStack(alignment: .leading) {
                                        Text(user["u_Name"] as? String ?? "Unknown")
                                            .font(.headline)
                                        
                                        Text(user["role"] as? String ?? "")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    Button {
                                        removeUser(user["u_Id"] as? Int ?? 0)
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundColor(.red)
                                            .font(.title3)
                                    }
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(15)
                                .shadow(radius: 2)
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top)
                    }
                    .refreshable {
                        fetchFridgeUsers()
                    }
                }
            }
      
            .toolbar {
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        addUser()
                    } label: {
                        Image(systemName: "person.badge.plus")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        logout()
                    } label: {
                        Image(systemName: "arrow.backward.circle")
                    }
                }
            }
        }
        .onAppear {
            fetchFridgeUsers()
        }
    }
    
    
    // 🔹 FETCH
    func fetchFridgeUsers() {
        loading = true
        
        Task {
            do {
                let fridge = try await ApiService.shared.getFridge(fridgeId: fridgeId)
                let userList = try await ApiService.shared.getFridgeUsers(fridgeId: fridgeId)
                
                await MainActor.run {
                    fridgeData = fridge
                    users = userList
                    loading = false
                }
                
            } catch {
                await MainActor.run {
                    loading = false
                }
            }
        }
    }
    
    
    // 🔹 ADD USER
    func addUser() {
        let newUserId = 20
        
        Task {
            let success = await ApiService.shared.addFridgeUser(
                fridgeId: fridgeId,
                userId: newUserId,
                role: "Member"
            )
            
            if success {
                await MainActor.run {
                    fetchFridgeUsers()
                }
            }
        }
    }
    
    
    // 🔹 REMOVE USER
    func removeUser(_ userId: Int) {
        Task {
            let success = await ApiService.shared.removeFridgeUser(
                fridgeId: fridgeId,
                userId: userId
            )
            
            if success {
                await MainActor.run {
                    fetchFridgeUsers()
                }
            }
        }
    }
    
    
    // 🔹 LOGOUT (FIXED)
    func logout() {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = scene.windows.first {
            
            window.rootViewController = UIHostingController(rootView: LoginView())
            window.makeKeyAndVisible()
        }
    }
}
