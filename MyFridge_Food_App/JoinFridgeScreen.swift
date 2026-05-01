//
//  JoinFridgeScreen.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 16/04/2026.
//
import SwiftUI

struct JoinFridgeScreen: View {
    
    let userId: Int
    
    @State private var fridgeCode = ""
    @State private var isLoading = false
    @State private var message = ""
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        
        VStack(spacing: 20) {
            
            Text("Join Fridge")
                .font(.title2)
                .bold()
            
            TextField("Fridge ID", text: $fridgeCode)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)
            
            if !message.isEmpty {
                Text(message).foregroundColor(.red)
            }
            
            Button {
                joinFridge()
            } label: {
                if isLoading {
                    ProgressView()
                } else {
                    Text("Join")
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
    
    func joinFridge() {
        
        guard !fridgeCode.isEmpty else {
            message = "Enter Fridge ID"
            return
        }
        
        isLoading = true
        
        Task {
            defer { isLoading = false }
            
            do {
                let success = try await ApiService.shared.joinFridge(
                    userId: userId,
                    fridgeCode: fridgeCode
                )
                
                if success {
                    NotificationCenter.default.post(name: NSNotification.Name("REFRESH_HOME"), object: nil)
                    dismiss()
                } else {
                    message = "Failed to join fridge"
                }
                
            } catch {
                message = "Error occurred"
            }
        }
    }
}
