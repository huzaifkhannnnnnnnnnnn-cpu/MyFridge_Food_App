import SwiftUI

struct HomeView: View {
    
    let userId: Int
    let fridgeId: Int
    
    @State private var fridgeItems: [[String: Any]] = []
    @State private var loading = true
    @State private var showFreezer = false
    
    @State private var selectedItem: [String: Any]? = nil
    @State private var showDeleteDialog = false
    @State private var showEditSheet = false
    
    @State private var showUseDialog = false
    @State private var useQuantity = ""
    
    var body: some View {
        VStack(spacing: 10) {
            
            Text("My Fridge")
                .font(.title2)
                .bold()
                .padding(.top, 10)
            
            // FILTER
            HStack(spacing: 0) {
                
                Button {
                    showFreezer = false
                } label: {
                    Text("Fridge")
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(showFreezer ? Color.clear : Color.green)
                        .foregroundColor(showFreezer ? .black : .white)
                }
                
                Button {
                    showFreezer = true
                } label: {
                    Text("Freezer")
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(showFreezer ? Color.green : Color.clear)
                        .foregroundColor(showFreezer ? .white : .black)
                }
            }
            .background(Color.gray.opacity(0.2))
            .cornerRadius(10)
            .padding(.horizontal)
            
            // CONTENT
            if loading {
                Spacer()
                ProgressView()
                Spacer()
            } else if filteredItems.isEmpty {
                Spacer()
                Text("No items found")
                Spacer()
            } else {
                List {
                    ForEach(filteredItems.indices, id: \.self) { index in
                        let item = filteredItems[index]
                        
                        FridgeItemRow(
                            item: item,
                            
                            onDelete: {
                                selectedItem = item
                                showDeleteDialog = true
                            },
                            
                            onEdit: {
                                selectedItem = item
                                showEditSheet = true
                            },
                            
                            onUse: {
                                selectedItem = item
                                showUseDialog = true
                            }
                        )
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
        
        // ✅ FLOATING ADD BUTTON (ONLY ADDITION)
        .overlay(
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    
                    NavigationLink {
                        AddItemView(
                            userId: userId,
                            fridgeId: fridgeId,
                            onItemAdded: {
                                fetchItems()
                            }
                        )
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 65, height: 65)
                            .background(Color.green)
                            .clipShape(Circle())
                            .shadow(radius: 6)
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                }
            }
        )
        
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink {
                    AddItemView(
                        userId: userId,
                        fridgeId: fridgeId,
                        onItemAdded: {
                            fetchItems()
                        }
                    )
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        
        .onAppear {
            fetchItems()
        }
        
        // EDIT
        .sheet(isPresented: $showEditSheet) {
            if let selectedItem = selectedItem {
                EditItemView(
                    item: selectedItem,
                    onUpdated: {
                        fetchItems()
                    }
                )
            }
        }
        
        // DELETE
        .alert("Delete Item", isPresented: $showDeleteDialog) {
            
            Button("Cancel", role: .cancel) { }
            
            Button("Delete", role: .destructive) {
                if let item = selectedItem {
                    deleteItem(item)
                }
            }
            
        } message: {
            Text("Are you sure you want to delete \(selectedItem?["item_Name"] as? String ?? "item")?")
        }
        
        // USE
        .sheet(isPresented: $showUseDialog) {
            
            VStack(spacing: 20) {
                
                Text("Use Item")
                    .font(.title2)
                    .bold()
                
                TextField("Enter quantity", text: $useQuantity)
                    .keyboardType(.numberPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                HStack {
                    
                    Button("Cancel") {
                        showUseDialog = false
                        useQuantity = ""
                    }
                    
                    Spacer()
                    
                    Button("Use") {
                        if let item = selectedItem {
                            useItem(item)
                        }
                        showUseDialog = false
                    }
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
        }
    }
    
    var filteredItems: [[String: Any]] {
        fridgeItems.filter { item in
            
            let value = item["IsFreezer"] ?? item["isFreezer"]
            
            let isFreezer: Bool
            
            if let boolVal = value as? Bool {
                isFreezer = boolVal
            } else if let intVal = value as? Int {
                isFreezer = intVal == 1
            } else if let strVal = value as? String {
                isFreezer = strVal.lowercased() == "true"
            } else {
                isFreezer = false
            }
            
            return isFreezer == showFreezer
        }
    }
    
    func fetchItems() {
        loading = true
        
        Task {
            do {
                let data = try await ApiService.shared.getFridgeItems(fridgeId: fridgeId)
                
                await MainActor.run {
                    fridgeItems = data
                    loading = false
                }
            } catch {
                await MainActor.run {
                    fridgeItems = []
                    loading = false
                }
            }
        }
    }
    
    func useItem(_ item: [String: Any]) {
        
        let useQty = Int(useQuantity) ?? 0
        if useQty <= 0 { return }
        
        let id = item["item_Id"] as? Int ?? 0
        
        Task {
            let success = await ApiService.shared.consumeItem(
                itemId: id,
                quantity: useQty
            )
            
            if success {
                await MainActor.run {
                    fetchItems()
                    useQuantity = ""
                }
            }
        }
    }
    
    func deleteItem(_ item: [String: Any]) {
        Task {
            let id =
                (item["item_Id"] as? Int) ??
                (item["Item_Id"] as? Int) ??
                (item["id"] as? Int) ??
                0
            
            let success = await ApiService.shared.deleteItem(itemId: id)
            
            if success {
                await MainActor.run {
                    fetchItems()
                }
            }
        }
    }
}
