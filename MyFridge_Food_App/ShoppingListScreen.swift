//
//  ShoppingListScreen.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 16/04/2026.
//

import SwiftUI

struct ShoppingListScreen: View {
    
    let fridgeId: Int
    
    @State private var expiringItems: [[String: Any]] = []
    @State private var isLoading = true
    @State private var expiryThresholdDays = 10
    
    var body: some View {
        NavigationView {
            VStack {
                
                // TITLE
                Text("Shopping List")
                    .font(.title2)
                    .bold()
                    .padding(.top, 10)
                
                // CONTENT
                if isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                else if expiringItems.isEmpty {
                    Spacer()
                    Text("No items near expiry")
                        .foregroundColor(.gray)
                    Spacer()
                }
                else {
                    List {
                        ForEach(expiringItems.indices, id: \.self) { index in
                            let item = expiringItems[index]
                            
                            if let expiryStr = item["expiry_Date"] as? String {
                                let expiryDate = parseDate(expiryStr)
                                let color = getItemColor(expiryDate)
                                
                                HStack(spacing: 15) {
                                    
                                    // ICON
                                    Circle()
                                        .fill(color)
                                        .frame(width: 45, height: 45)
                                        .overlay(
                                            Image(systemName: "cart.fill")
                                                .foregroundColor(.white)
                                                .font(.system(size: 18))
                                        )
                                    
                                    // INFO
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item["item_Name"] as? String ?? "Unnamed")
                                            .font(.system(size: 16, weight: .semibold))
                                        
                                        Text("Expires: \(String(expiryStr.prefix(10)))")
                                            .font(.system(size: 13))
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    // QUANTITY
                                    VStack(alignment: .trailing) {
                                        let qty = item["quantity"] as? Double ?? 0
                                        let unit = item["unit"] as? String ?? ""
                                        
                                        Text("\(qty, specifier: "%.0f") \(unit)")
                                            .font(.system(size: 14, weight: .bold))
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 5)
                                            .background(Color.gray.opacity(0.15))
                                            .cornerRadius(8)
                                    }
                                }
                                .padding(.vertical, 6)
                            }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        fetchExpiringSoon()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
            .onAppear {
                fetchExpiringSoon()
            }
        }
    }
    
    // MARK: - API
    
    func fetchExpiringSoon() {
        isLoading = true
        
        Task {
            do {
                let allItems = try await ApiService.shared.getFridgeItems(fridgeId: fridgeId)
                
                let now = Date()
                let thresholdDate = Calendar.current.date(byAdding: .day, value: expiryThresholdDays, to: now)!
                
                var filtered: [[String: Any]] = []
                
                for item in allItems {
                    if let expiryStr = item["expiry_Date"] as? String {
                        let expiryDate = parseDate(expiryStr)
                        
                        if expiryDate <= Calendar.current.date(byAdding: .day, value: 1, to: thresholdDate)! {
                            filtered.append(item)
                        }
                    }
                }
                
                filtered.sort { a, b in
                    let aDate = parseDate(a["expiry_Date"] as? String ?? "")
                    let bDate = parseDate(b["expiry_Date"] as? String ?? "")
                    
                    return aDate < bDate
                }
                
                expiringItems = filtered
                isLoading = false
                
            } catch {
                print("ERROR:", error)
                isLoading = false
            }
        }
    }
    
    // MARK: - HELPERS
    
    func parseDate(_ dateStr: String) -> Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: String(dateStr.prefix(10))) ?? Date()
    }
    
    func getItemColor(_ expiryDate: Date) -> Color {
        let now = Date()
        
        if expiryDate < now {
            return .red
        } else if Calendar.current.dateComponents([.day], from: now, to: expiryDate).day ?? 0 <= 3 {
            return .orange
        } else {
            return .green
        }
    }
}
