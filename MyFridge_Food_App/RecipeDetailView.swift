//
//  RecipeDetailView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 14/04/2026.
//
import SwiftUI

struct RecipeDetailView: View {
    
    var recipeId: Int
    var recipeName: String
    var fridgeId: Int
    var ingredients: [[String: Any]]
    var fridgeItems: [[String: Any]]
    var dismiss: () -> Void
    
    @State private var showPopup = false
    @State private var missingItems: [String] = []
    
    var body: some View {
        
        ScrollView {
            
            let imageName = recipeName
                .lowercased()
                .replacingOccurrences(of: " ", with: "_")

            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 250)
            
            VStack(alignment: .leading, spacing: 15) {
                
                Text(recipeName)
                    .font(.title)
                    .bold()
                
                Text("Ingredients")
                    .font(.headline)
                
                ForEach(getIngredients(), id: \.self) { item in
                    Text("• \(item)")
                }
                
                Button("Check Ingredients") {
                    checkIngredients()
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(10)
                
                Button("Cook Recipe") {
                    cookNow()
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .padding()
        }
        .sheet(isPresented: $showPopup) {
            MissingIngredientsView(missingItems: missingItems)
        }
    }
    
    func getIngredients() -> [String] {
        let recipeIngs = ingredients.filter {
            ($0["Recipe_Id"] as? Int) == recipeId
        }
        
        return recipeIngs.map {
            "Category \($0["Cat_Id"] ?? 0)"
        }
    }
    
    func checkIngredients() {
        let helper = RecipeHelper()
        
        missingItems = helper.getMissingItems(
            recipeId: recipeId,
            fridgeItems: fridgeItems,
            ingredients: ingredients
        )
        
        if !missingItems.isEmpty {
            showPopup = true
        }
    }
    
    func cookNow() {
        Task {
            let success = await ApiService.shared.cookRecipe(
                fridgeId: fridgeId,
                recipeId: recipeId
            )
            
            if success {
                dismiss()
            }
        }
    }
}
