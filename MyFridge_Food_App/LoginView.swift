//
//  LoginView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 26/03/2026.
//
//
//  LoginView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 26/03/2026.
//
import SwiftUI

struct LoginView: View {
    
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage = ""
    
    @State private var isLoading = false
    @State private var passwordVisible = false
    
    @State private var navigateToSetup = false
    @State private var navigateToHome = false
    @State private var navigateToSelectFridge = false
    
    @State private var userId = 0
    @State private var fridgeId = 0
    @State private var fridges: [[String: Any]] = []
    
    var body: some View {
        
        NavigationView {
            
            VStack(spacing: 20) {
                
                Spacer()
                
                Image(systemName: "lock.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.blue)
                
                Text("Login")
                    .font(.largeTitle)
                    .bold()
                
                TextField("Email", text: $email)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                
                HStack {
                    if passwordVisible {
                        TextField("Password", text: $password)
                    } else {
                        SecureField("Password", text: $password)
                    }
                    
                    Button {
                        passwordVisible.toggle()
                    } label: {
                        Image(systemName: passwordVisible ? "eye" : "eye.slash")
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
                
                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.red)
                }
                
                Button {
                    loginUser()
                } label: {
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("Login").bold()
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
                
                NavigationLink("Sign Up", destination: SignupView())
                
                Spacer()
                
                // NAVIGATION LINKS
                Group {
                    NavigationLink(
                        destination: FirstTimeSetupView(userId: userId),
                        isActive: $navigateToSetup
                    ) { EmptyView() }
                    
                    NavigationLink(
                        destination: MainView(userId: userId, fridgeId: fridgeId),
                        isActive: $navigateToHome
                    ) { EmptyView() }
                    
                    NavigationLink(
                        destination: SelectFridgeView(userId: userId, fridges: fridges),
                        isActive: $navigateToSelectFridge
                    ) { EmptyView() }
                }
            }
            .padding()
        }
    }
    
    func loginUser() {
        
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "All fields are required"
            return
        }
        
        isLoading = true
        errorMessage = ""
        
        Task {
            defer {
                Task { @MainActor in
                    isLoading = false
                }
            }
            
            do {
                let result = try await ApiService.shared.login(
                    email: email,
                    password: password
                )
                
                let list: [[String: Any]]
                
                if let array = result as? [[String: Any]] {
                    list = array
                } else if let dict = result as? [String: Any] {
                    list = [dict]
                } else {
                    list = []
                }
                
                guard !list.isEmpty else {
                    throw NSError(domain: "No user found", code: 0)
                }
                
                let uid = list[0]["u_Id"] as? Int ?? 0
                
                let validFridges = list.filter {
                    ($0["fridgeId"] as? Int ?? 0) != 0
                }
                
                await MainActor.run {
                    userId = uid
                    fridges = validFridges
                    
                    if validFridges.isEmpty {
                        navigateToSetup = true
                    } else if validFridges.count == 1 {
                        fridgeId = validFridges[0]["fridgeId"] as? Int ?? 0
                        navigateToHome = true
                    } else {
                        navigateToSelectFridge = true
                    }
                }
                
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}
