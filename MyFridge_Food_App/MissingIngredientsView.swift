//
//  MissingIngredientsView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 14/04/2026.
//

import SwiftUI

struct MissingIngredientsView: View {
    
    var missingItems: [String]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        
        VStack(spacing: 20) {
            
            Text("Missing Ingredients")
                .font(.title2)
                .bold()
            
            if missingItems.isEmpty {
                Text("✅ All ingredients available!")
                    .foregroundColor(.green)
            } else {
                ForEach(missingItems, id: \.self) { item in
                    Text("• \(item)")
                        .foregroundColor(.red)
                }
            }
            
            Button("OK") {
                dismiss()
            }
        }
        .padding()
    }
}
