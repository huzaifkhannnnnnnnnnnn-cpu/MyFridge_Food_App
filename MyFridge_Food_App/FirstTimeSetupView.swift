//
//  FirstTimeSetupView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 27/03/2026.
//
import SwiftUI

struct FirstTimeSetupView: View {
    
    var userId: Int
    
    @State private var goToCreate = false
    @State private var goToJoin = false
    
    var body: some View {
        ZStack {
            
            LinearGradient(
                colors: [Color.green.opacity(0.7), Color.green],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 25) {
                
                Image(systemName: "refrigerator")
                    .resizable()
                    .frame(width: 80, height: 100)
                    .foregroundColor(.white)
                
                Text("Welcome!\nCreate or Join a Fridge")
                    .font(.title2)
                    .bold()
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                
                Button {
                    goToCreate = true
                } label: {
                    Text("Create New Fridge")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .foregroundColor(.green)
                        .cornerRadius(12)
                }
                
                Button {
                    goToJoin = true
                } label: {
                    Text("Join Existing Fridge")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white, lineWidth: 2)
                        )
                        .foregroundColor(.white)
                }
                
                NavigationLink(
                    destination: CreateFridgeScreen(userId: userId),
                    isActive: $goToCreate
                ) { EmptyView() }
                
                NavigationLink(
                    destination: JoinFridgeScreen(userId: userId),
                    isActive: $goToJoin
                ) { EmptyView() }
            }
            .padding()
        }
    }
}
