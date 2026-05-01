//
//  ApiService.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 26/03/2026.
//
import Foundation

class ApiService {
    static let shared = ApiService()
    
    let baseUrl = "http://192.168.1.15:5073/api"  //192.168.1.12:  10.106.166.232
    
    // LOGIN
    func login(email: String, password: String) async throws -> [String: Any] {
        
        guard let url = URL(string: "\(baseUrl)/users/login") else {
            throw URLError(.badURL)
        }
        
        // 🔥 IMPORTANT FIX (lowercase keys)
        let body: [String: Any] = [
            "email": email,
            "password": password
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // 🔍 DEBUG PRINTS (VERY IMPORTANT)
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
        print("STATUS CODE:", statusCode)
        print("RESPONSE:", String(data: data, encoding: .utf8) ?? "no data")
        
        guard statusCode == 200 else {
            throw NSError(domain: "Login failed", code: statusCode)
        }
        
        return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
    }
    
    
    // REGISTER
    func register(name: String, email: String, password: String) async throws -> String {
        
        guard let url = URL(string: "\(baseUrl)/users/register") else {
            throw URLError(.badURL)
        }
        
        let body: [String: Any] = [
            "u_Name": name,
            "email": email,
            "password": password
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
        print("REGISTER STATUS:", statusCode)
        print("REGISTER RESPONSE:", String(data: data, encoding: .utf8) ?? "")
        
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        return json?["message"] as? String ?? "Registered"
    }
    
    
    func getItems(fridgeId: Int) async throws -> [[String: Any]] {
        
        guard let url = URL(string: "\(baseUrl)/items/\(fridgeId)") else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]]
        
        return json ?? []
    }
    
    
    
    func createFridge(userId: Int, name: String, rating: Int) async throws -> [String: Any] {
        
        guard let url = URL(string: "\(baseUrl)/fridge") else {
            throw URLError(.badURL)
        }
        
        let body: [String: Any] = [
            "U_Id": userId,
            "Fridge_Name": name,
            "Rating": rating
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
        print("CREATE FRIDGE STATUS:", statusCode)
        print("CREATE FRIDGE RESPONSE:", String(data: data, encoding: .utf8) ?? "")
        
        // ✅ FIXED
        guard statusCode == 200 || statusCode == 201 else {
            throw NSError(domain: "Create fridge failed", code: statusCode)
        }
        
        return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
    }
    
    
    func deleteItem(itemId: Int) async -> Bool {
        
        guard let url = URL(string: "\(baseUrl)/items/\(itemId)") else {
            return false
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            print("DELETE API STATUS:", status)
           
            
            return status == 200
        } catch {
            return false
        }
    }
    
    
    // EDIT
    func editItem(updatedItem: [String: Any]) async -> Bool {
        
        guard let url = URL(string: "\(baseUrl)/items") else {
            return false
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: updatedItem)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            print("EDIT API STATUS:", status)
            
            return status == 200
        } catch {
            return false
        }
    }


    
    
    func getFridgeItems(fridgeId: Int) async throws -> [[String: Any]] {
        
        print("FRIDGE ID USING:", fridgeId) // 🔥 DEBUG
        
        guard let url = URL(string: "\(baseUrl)/items/\(fridgeId)") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        print("STATUS:", (response as? HTTPURLResponse)?.statusCode ?? 0)
        print("RAW ITEMS:", String(data: data, encoding: .utf8) ?? "empty")
        
        let json = try JSONSerialization.jsonObject(with: data) as? [[String: Any]]
        
        return json ?? []
    }
    
    
    // USE
    func consumeItem(itemId: Int, quantity: Int) async -> Bool {
        
        guard let url = URL(string: "\(baseUrl)/items/consume/\(itemId)") else {
            return false
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "quantity": quantity
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            print("CONSUME API STATUS:", status)
            
            return status == 200
        } catch {
            return false
        }
    }
    
    
    
    func addItem(
        userId: Int,
        itemName: String,
        quantity: Double,
        unit: String,
        expiryDate: String,
        fridgeId: Int,
        categoryId: Int,
        categoryName: String,
        isFreezer: Bool
    ) async throws -> String {
        print("FRIDGE ID SENDING:", fridgeId)
        
        guard let url = URL(string: "\(baseUrl)/items") else {
            throw URLError(.badURL)
        }
        
        // 🔥 DATE FIX
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"

        let createdAt = formatter.string(from: Date())

        let body: [String: Any] = [
            "Item_Name": itemName,
            "Quantity": quantity,
            "Unit": unit,
            "Expiry_Date": expiryDate,
            "Fridge_Id": fridgeId,   // 🔥 ONLY THIS (no FridgeId)
            "Cat_Id": categoryId,
            "IsFreezer": isFreezer,
            "Created_At": createdAt
        ]
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        // 🔥 API CALL
        let (data, response) = try await URLSession.shared.data(for: request)
        
        let raw = String(data: data, encoding: .utf8) ?? "empty"
        print("RAW:", raw)
        
        // 🔥 STATUS CHECK (MOST IMPORTANT)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        if httpResponse.statusCode == 200 {
            return "Item Added"
        } else {
            throw NSError(
                domain: "",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: raw]
            )
        }
    }
    
    
    // 🔹 GET SINGLE FRIDGE
    func getFridge(fridgeId: Int) async throws -> [String: Any] {
        
        guard let url = URL(string: "\(baseUrl)/fridge/\(fridgeId)") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        
        guard status == 200 else {
            throw NSError(domain: "Fridge fetch failed", code: status)
        }
        
        return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
    }
    
    
    
    func cookRecipe(fridgeId: Int, recipeId: Int) async -> Bool {
        
        guard let url = URL(string: "\(baseUrl)/items/cook-recipe") else {
            return false
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "FridgeId": fridgeId,
            "RecipeId": recipeId
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            
            return status == 200
            
        } catch {
            print("COOK ERROR:", error)
            return false
        }
    }
    
    
    
    // ✅ FINAL - KEEP THIS ONLY
    func getRecipes(fridgeId: Int) async throws -> [[String: Any]] {
        
        guard let url = URL(string: "\(baseUrl)/recipes/\(fridgeId)") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        print("RECIPES RAW:", String(data: data, encoding: .utf8) ?? "")
        
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
        
        guard statusCode == 200 else {
            throw NSError(domain: "Failed", code: statusCode)
        }
        
        return try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []
    }


    // ✅ FINAL - KEEP THIS ONLY
    func getRecipeIngredients() async throws -> [[String: Any]] {
        
        guard let url = URL(string: "\(baseUrl)/RecipeIngredients") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        print("INGREDIENTS RAW:", String(data: data, encoding: .utf8) ?? "")
        
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
        
        guard statusCode == 200 else {
            throw NSError(domain: "Failed", code: statusCode)
        }
        
        return try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []
    }
    
    
    func getActivityLogs(fridgeId: Int) async throws -> [[String: Any]] {

        guard let url = URL(string: "\(baseUrl)/ActivityLogs/\(fridgeId)") else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        let status = (response as? HTTPURLResponse)?.statusCode ?? 0

        print("ACTIVITY STATUS:", status)
        print("ACTIVITY RAW:", String(data: data, encoding: .utf8) ?? "")

        guard status == 200 else {
            throw NSError(domain: "Activity failed", code: status)
        }

        return try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []
    }
    
    
    //JOin fridge 
    func joinFridge(userId: Int, fridgeCode: String) async throws -> Bool {
        
        guard let url = URL(string: "\(baseUrl)/fridge/join") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "UserId": userId,
            "FridgeCode": fridgeCode
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        
        print("JOIN STATUS:", status)
        print("JOIN RESPONSE:", String(data: data, encoding: .utf8) ?? "")
        
        return status == 200 || status == 201
    }
    
    
    // 🔹 GET USERS
    func getFridgeUsers(fridgeId: Int) async throws -> [[String: Any]] {
        
        guard let url = URL(string: "\(baseUrl)/fridge/users/\(fridgeId)") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        
        guard status == 200 else {
            throw NSError(domain: "Users fetch failed", code: status)
        }
        
        return try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []
    }
    
    
    // 🔹 ADD USER
    func addFridgeUser(fridgeId: Int, userId: Int, role: String) async -> Bool {
        
        guard let url = URL(string: "\(baseUrl)/fridge/users") else {
            return false
        }
        
        let body: [String: Any] = [
            "Fridge_Id": fridgeId,
            "U_Id": userId,
            "Role": role
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            
            return status == 200 || status == 201
            
        } catch {
            return false
        }
    }
    
    // 🔹 REMOVE USER
    func removeFridgeUser(fridgeId: Int, userId: Int) async -> Bool {
        
        guard let url = URL(string: "\(baseUrl)/fridge/users/\(fridgeId)/\(userId)") else {
            return false
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            
            return status == 200
            
        } catch {
            return false
        }
    }
    
}
