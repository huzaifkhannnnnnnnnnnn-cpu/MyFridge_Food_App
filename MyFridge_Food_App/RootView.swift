//
//  RootView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 16/04/2026.
//

import SwiftUI

struct RootView: View {
    
    let userId: Int
    let fridgeId: Int
    
    var body: some View {
        NavigationView {
            MainView(userId: userId, fridgeId: fridgeId)
        }
    }
}
