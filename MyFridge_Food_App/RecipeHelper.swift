//
//  RecipeHelper.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 14/04/2026.
//
import Foundation

class RecipeHelper {
    
    func canMakeRecipe(
        recipeId: Int,
        fridgeItems: [[String: Any]],
        ingredients: [[String: Any]]
    ) -> Bool {
        
        let recipeIngs = ingredients.filter {
            ($0["Recipe_Id"] as? Int) == recipeId
        }
        
        return recipeIngs.allSatisfy { ing in
            
            let catId =
                (ing["Cat_Id"] as? Int) ??
                (ing["cat_Id"] as? Int) ?? 0
            
            let required =
                (ing["Quantity"] as? Double) ??
                (ing["quantity"] as? Double) ?? 0
            
            let fridgeItem = fridgeItems.first {
                let itemCat =
                    ($0["Cat_Id"] as? Int) ??
                    ($0["cat_Id"] as? Int) ?? 0
                
                return itemCat == catId
            }
            
            let available =
                (fridgeItem?["Quantity"] as? Double) ??
                (fridgeItem?["quantity"] as? Double) ?? 0
            
            return available >= required
        }
    }
    
    func getMissingItems(
        recipeId: Int,
        fridgeItems: [[String: Any]],
        ingredients: [[String: Any]]
    ) -> [String] {
        
        let recipeIngs = ingredients.filter {
            ($0["Recipe_Id"] as? Int) == recipeId
        }
        
        var missing: [String] = []
        
        for ing in recipeIngs {
            
            let catId =
                (ing["Cat_Id"] as? Int) ??
                (ing["cat_Id"] as? Int) ?? 0
            
            let required =
                (ing["Quantity"] as? Double) ??
                (ing["quantity"] as? Double) ?? 0
            
            let fridgeItem = fridgeItems.first {
                let itemCat =
                    ($0["Cat_Id"] as? Int) ??
                    ($0["cat_Id"] as? Int) ?? 0
                
                return itemCat == catId
            }
            
            let available =
                (fridgeItem?["Quantity"] as? Double) ??
                (fridgeItem?["quantity"] as? Double) ?? 0
            
            if available < required {
                missing.append("Category \(catId)")
            }
        }
        
        return missing
    }
}
