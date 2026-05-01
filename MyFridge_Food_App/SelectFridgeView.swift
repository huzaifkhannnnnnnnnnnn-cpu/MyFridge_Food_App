//
//  SelectFridgeView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 16/04/2026.
//

import SwiftUI

struct SelectFridgeView: View {
    
    var userId: Int
    var fridges: [[String: Any]]
    
    var body: some View {
        List(fridges.indices, id: \.self) { index in
            
            let fridge = fridges[index]
            let id = fridge["fridgeId"] as? Int ?? 0
            
            NavigationLink(
                "Fridge \(id)",
                destination: MainView(userId: userId, fridgeId: id)
            )
        }
        .navigationTitle("Select Fridge")
    }
}
