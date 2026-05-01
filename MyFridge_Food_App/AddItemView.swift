import SwiftUI

struct AddItemView: View {
    
    var userId: Int
    var fridgeId: Int
    var onItemAdded: (() -> Void)?
    
    @Environment(\.dismiss) var dismiss
    
    @State private var name = ""
    @State private var quantity = ""
    @State private var expiryDate = Date()
    @State private var selectedUnit = "Kg"
    @State private var selectedCategory = "Dairy"
    @State private var customCategory = ""
    
    @State private var useCustomCategory = false
    @State private var isFreezer = false
    @State private var isLoading = false
    
    let units = ["Liters", "Kg", "Pieces", "Pack"]
    
    // 🔥 FIXED: stable category list (NO RANDOM ORDER)
    let categories = ["Dairy", "Fruit", "Vegetable", "Meat", "Frozen"]
    
    // 🔥 mapping (must match EXACT names above)
    let categoryMap: [String: Int] = [
        "Dairy": 6,
        "Fruit": 7,
        "Vegetable": 8,
        "Meat": 9,
        "Frozen": 10
    ]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                
                Text("Add New Item")
                    .font(.title)
                    .bold()
                
                TextField("Item Name", text: $name)
                    .textFieldStyle(.roundedBorder)
                
                HStack {
                    TextField("Qty", text: $quantity)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                    
                    Picker("Unit", selection: $selectedUnit) {
                        ForEach(units, id: \.self) { unit in
                            Text(unit)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                DatePicker("Expiry Date",
                           selection: $expiryDate,
                           displayedComponents: .date)
                
                Divider()
                
                Toggle("Freezer Item?", isOn: $isFreezer)
                Toggle("Custom Category?", isOn: $useCustomCategory)
                
                // 🔥 CATEGORY SECTION FIXED
                if useCustomCategory {
                    TextField("Custom Category", text: $customCategory)
                        .textFieldStyle(.roundedBorder)
                } else {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { item in
                            Text(item)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Button(action: submitData) {
                    if isLoading {
                        ProgressView()
                    } else {
                        Text("SAVE ITEM")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
            }
            .padding()
           
        }
    }
    
    func submitData() {
        
        guard !name.isEmpty,
              let qty = Double(quantity) else { return }
        
        isLoading = true
        
        Task {
            
            let categoryName = useCustomCategory ? customCategory : selectedCategory
            
            // 🔥 SAFE CATEGORY FIX (NO MORE DAIRY BUG)
            guard let categoryId = useCustomCategory
                    ? 6
                    : categoryMap[selectedCategory] else {
                
                print(" CATEGORY ERROR:", selectedCategory)
                isLoading = false
                return
            }
            
            // 🔥 DEBUG (optional)
            print("SELECTED CATEGORY:", selectedCategory)
            print("CATEGORY ID:", categoryId)
            
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let expiry = formatter.string(from: expiryDate)
            
            print("FRIDGE ID:", fridgeId)
            print("IS FREEZER:", isFreezer)
            
            do {
                let msg = try await ApiService.shared.addItem(
                    userId: userId,
                    itemName: name,
                    quantity: qty,
                    unit: selectedUnit,
                    expiryDate: expiry,
                    fridgeId: fridgeId,
                    categoryId: categoryId,
                    categoryName: categoryName,
                    isFreezer: isFreezer
                )
                
                print(msg)
                
                await MainActor.run {
                    onItemAdded?()
                    dismiss()
                }
                
            } catch {
                print("ERROR:", error)
            }
            
            isLoading = false
        }
    }
}
