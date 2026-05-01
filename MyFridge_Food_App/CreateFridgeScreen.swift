//
//  CreateFridgeScreen.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 16/04/2026.
//

import SwiftUI

struct CreateFridgeScreen: View {
    
    let userId: Int
    
    @State private var fridgeName = ""
    @State private var rating = 1
    @State private var isLoading = false
    @State private var message = ""
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        
        VStack(spacing: 20) {
            
            Text("Create Fridge")
                .font(.title2)
                .bold()
            
            TextField("Fridge Name", text: $fridgeName)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            
            Picker("Rating", selection: $rating) {
                Text("1 Star").tag(1)
                Text("2 Stars").tag(2)
                Text("3 Stars").tag(3)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            
            if !message.isEmpty {
                Text(message).foregroundColor(.red)
            }
            
            Button {
                createFridge()
            } label: {
                if isLoading {
                    ProgressView()
                } else {
                    Text("Create")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .padding()
    }
    
    func createFridge() {
        guard !fridgeName.isEmpty else {
            message = "Enter fridge name"
            return
        }
        
        isLoading = true
        
        Task {
            defer { isLoading = false }
            
            do {
                let result = try await ApiService.shared.createFridge(
                    userId: userId,
                    name: fridgeName,
                    rating: rating
                )
                
                print("CREATE:", result)
                
                // 🔥 NOTIFY HOME
                NotificationCenter.default.post(name: NSNotification.Name("REFRESH_HOME"), object: nil)
                dismiss()
          
                
            } catch {
                message = "Error creating fridge"
            }
        }
    }
}
