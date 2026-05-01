//
//  FridgeItemRow.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 27/03/2026.
//
import SwiftUI

struct FridgeItemRow: View {
    
    let item: [String: Any]
    
    var onDelete: () -> Void
    var onEdit: () -> Void
    var onUse: () -> Void
    
    var body: some View {
        
        let name = item["item_Name"] as? String ?? "Item"
        let quantity =
            (item["quantity"] as? Int) ??
            (item["Quantity"] as? Int) ??
            1
        
        let unit = item["unit"] as? String ?? ""
        let category = item["cat_Name"] as? String ?? ""
        let expiry = item["expiry_Date"] as? String ?? ""
        
        HStack(spacing: 15) {
            
            Image((item["item_Name"] as? String ?? ""))
                .resizable()
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(name)
                    .font(.headline)
                
                Text("\(quantity) \(unit)")
                    .foregroundColor(quantity == 0 ? .red : .green)
                
                Text(category)
                    .foregroundColor(.orange)
                
                Text("Expiry: \(expiry)")
                    .font(.caption)
                    .foregroundColor(expiryColor(expiry))
            }
            
            Spacer()
            
            HStack(spacing: 15) {
                
                Button(action: {
                    print("USE CLICKED")
                    onUse()
                }) {
                    Image(systemName: "minus.circle")
                        .foregroundColor(.red)
                }
                .contentShape(Rectangle())

                Button(action: {
                    print("EDIT CLICKED")
                    onEdit()
                }) {
                    Image(systemName: "pencil")
                        .foregroundColor(.blue)
                }
                .contentShape(Rectangle())

                Button(action: {
                    print("DELETE CLICKED") // 🔥 DEBUG
                    onDelete()
                }) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain) // 🔥 IMPORTANT FIX
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(radius: 3)
        .contentShape(Rectangle()) // 🔥 FIX
        .onTapGesture {
            // ❌ prevent full row tap
        }
    }
    
    func expiryColor(_ date: String) -> Color {
        guard let expiry = ISO8601DateFormatter().date(from: date) else {
            return .gray
        }
        
        let now = Date()
        
        if expiry < now {
            return .red
        } else if Calendar.current.dateComponents([.day], from: now, to: expiry).day ?? 0 <= 3 {
            return .orange
        } else {
            return .gray
        }
    }
}
