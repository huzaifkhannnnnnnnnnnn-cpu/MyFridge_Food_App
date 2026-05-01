//
//  SignupView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 26/03/2026.
//

import SwiftUI

struct SignupView: View {
    
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var message = ""
    
    var body: some View {
        VStack(spacing: 16) {
            
            Text("Sign Up")
                .font(.largeTitle)
                .bold()
            
            //  Name
            TextField("Name", text: $name)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
            
            //  Email
            TextField("Email", text: $email)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
            
            //  Password
            SecureField("Password", text: $password)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
            
            // 🔘 Register Button
            Button("Register") {
                registerUser()
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(10)
            
            //  Message
            if !message.isEmpty {
                Text(message)
                    .foregroundColor(.green)
                    .font(.caption)
            }
        }
        .padding()
    }
    
    func registerUser() {
        Task {
            do {
                let msg = try await ApiService.shared.register(
                    name: name,
                    email: email,
                    password: password
                )
                message = msg
            } catch {
                message = "Error"
            }
        }
    }
}
struct SignupView_Previews: PreviewProvider {
    static var previews: some View {
        SignupView()
    }
}
