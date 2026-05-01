//
//  RecipesView.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 14/04/2026.
//
import SwiftUI

struct RecipesView: View {
    
    var fridgeId: Int
    
    @State private var recipes: [[String: Any]] = []
    @State private var ingredients: [[String: Any]] = []
    @State private var fridgeItems: [[String: Any]] = []
    @State private var loading = true
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        
        NavigationView {
            
                
    
                
                if loading {
                    ProgressView()
                } else {
                    
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            
                            ForEach(recipes.indices, id: \.self) { index in
                                
                                let recipe = recipes[index]
                                let id = recipe["recipe_Id"] as? Int ?? 0
                                let name = recipe["recipe_Name"] as? String ?? ""
                                
                                let helper = RecipeHelper()
                                
                                let canMake = helper.canMakeRecipe(
                                    recipeId: id,
                                    fridgeItems: fridgeItems,
                                    ingredients: ingredients
                                )
                                
                                NavigationLink(
                                    destination: RecipeDetailView(
                                        recipeId: id,
                                        recipeName: name,
                                        fridgeId: fridgeId,
                                        ingredients: ingredients,
                                        fridgeItems: fridgeItems,
                                        dismiss: {
                                            Task { await loadData() }
                                        }
                                    )
                                ) {
                                    VStack(alignment: .leading) {
                                        
                                        Image("food_placeholder")
                                            .resizable()
                                            .scaledToFill()
                                            .frame(height: 120)
                                            .cornerRadius(12)
                                        
                                        Text(name)
                                            .font(.headline)
                                        
                                        Text(canMake ? "Ready to Cook" : "Missing Items")
                                            .foregroundColor(canMake ? .green : .red)
                                            .font(.caption)
                                    }
                                    .padding(8)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .shadow(radius: 2)
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .onAppear {
                loadData()
            }
        }

    
    func loadData() {
        Task {
            do {
                let r = try await ApiService.shared.getRecipes(fridgeId: fridgeId)
                let i = try await ApiService.shared.getRecipeIngredients()
                let f = try await ApiService.shared.getFridgeItems(fridgeId: fridgeId)
                
                await MainActor.run {
                    recipes = r
                    ingredients = i
                    fridgeItems = f
                    loading = false
                }
            } catch {
                print("ERROR:", error)
                loading = false
            }
        }
    }
}
