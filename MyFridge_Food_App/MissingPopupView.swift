//
//  MissingPopupView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 14/04/2026.
//

import SwiftUI

struct MissingPopupView: View {
    
    var missingItems: [[String: Any]]
    var onClose: () -> Void
    
    var body: some View {
        
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 15) {
                
                Text("Missing Ingredients")
                    .font(.title2)
                    .bold()
                
                ForEach(missingItems.indices, id: \.self) { i in
                    let item = missingItems[i]
                    
                    let catId = item["Cat_Id"] as? Int ?? 0
                    let qty = item["Quantity"] as? Double ?? 0
                    let unit = item["Unit"] as? String ?? ""
                    
                    Text("• Cat \(catId) → Need \(qty, specifier: "%.1f") \(unit)")
                        .foregroundColor(.red)
                }
                
                Button("Close") {
                    onClose()
                }
                .padding()
            }
            .padding()
            .background(Color.white)
            .cornerRadius(20)
            .frame(width: 300)
        }
    }
}
