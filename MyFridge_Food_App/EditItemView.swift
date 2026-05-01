//
//  EditItemView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 27/03/2026.
//
import SwiftUI

struct EditItemView: View {
    
    var item: [String: Any]
    var onUpdated: () -> Void
    
    @Environment(\.dismiss) var dismiss
    
    @State private var name: String = ""
    @State private var quantity: String = ""
    @State private var expiryDate: String = ""
    @State private var selectedUnit: String = "Kg"
    @State private var isFreezer: Bool = false
    @State private var isSaving = false
    
    let units = ["Kg", "Liters", "Pieces", "Pack"]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                Text("Edit Item Details")
                    .font(.title)
                    .bold()
                
                TextField("Item Name", text: $name)
                    .textFieldStyle(.roundedBorder)
                
                HStack {
                    TextField("Qty", text: $quantity)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                    
                    Picker("Unit", selection: $selectedUnit) {
                        ForEach(units, id: \.self) {
                            Text($0)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                DatePicker(
                    "Expiry Date",
                    selection: Binding(
                        get: {
                            ISO8601DateFormatter().date(from: expiryDate) ?? Date()
                        },
                        set: { newValue in
                            expiryDate = ISO8601DateFormatter().string(from: newValue)
                        }
                    ),
                    displayedComponents: .date
                )
                
                Toggle("Freezer Item?", isOn: $isFreezer)
                
                Button(action: saveChanges) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Text("SAVE CHANGES")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                
                Button("Cancel") {
                    dismiss()
                }
                .foregroundColor(.gray)
            }
            .padding()
        }
        .onAppear {
            loadData()
        }
    }
    
    func loadData() {
        name = item["item_Name"] as? String ?? ""
        quantity = "\(item["quantity"] ?? "")"
        expiryDate = item["expiry_Date"] as? String ?? ""
        selectedUnit = item["unit"] as? String ?? "Kg"
        isFreezer = item["isFreezer"] as? Bool ?? false
    }
    
    func saveChanges() {
        isSaving = true
        
        Task {
            let updatedItem: [String: Any] = [
                "Item_Id": item["item_Id"] ?? 0,
                "Item_Name": name,
                "Quantity": Double(quantity) ?? 0,
                "Unit": selectedUnit,
                "Expiry_Date": expiryDate,
                "Fridge_Id": item["fridge_Id"] ?? 0,
                "Cat_Id": item["cat_Id"] ?? 0,
                "IsFreezer": isFreezer
            
            ]
            
            print("EDIT PAYLOAD:", updatedItem)
            
            let success = await ApiService.shared.editItem(updatedItem: updatedItem)
            
            if success {
                dismiss()   // ✅ FIRST
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    onUpdated()   // ✅ THEN REFRESH
                }
            }
            
            isSaving = false
        }
    }
}
