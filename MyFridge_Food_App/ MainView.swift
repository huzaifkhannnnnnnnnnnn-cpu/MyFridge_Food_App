import SwiftUI

struct MainView: View {
    
    let userId: Int
    let fridgeId: Int
    
    @State private var selectedTab = 0
    @State private var showMenu = false
    @State private var showHistory = false
    
    var body: some View {
        NavigationView {
            
            TabView(selection: $selectedTab) {
                
                HomeView(userId: userId, fridgeId: fridgeId)
                    .tabItem {
                        Image(systemName: "house.fill")
                        Text("Home")
                    }
                    .tag(0)
                
                ShoppingListScreen(fridgeId: fridgeId)
                    .tabItem {
                        Image(systemName: "cart.fill")
                        Text("Shopping")
                    }
                    .tag(1)
                
                RecipesView(fridgeId: fridgeId)
                    .tabItem {
                        Image(systemName: "fork.knife")
                        Text("Recipes")
                    }
                    .tag(2)
                
                FridgeUsersView(fridgeId: fridgeId)
                    .tabItem {
                        Image(systemName: "person.3.fill")
                        Text("Users")
                    }
                    .tag(3)
            }
            .tint(.green)
            
            // ✅ TITLE CONTROL HERE ONLY
            .navigationTitle(tabTitle())
            .navigationBarTitleDisplayMode(.large)
            
            // ✅ ONLY ONE TOOLBAR HERE
            .toolbar {
                
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    
                    Button {
                        showHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                    
                    Button {
                        showMenu = true
                    } label: {
                        Image(systemName: "ellipsis")
                    }
                }
            }
        }
        
        // SHEETS OUTSIDE NAV VIEW
        .sheet(isPresented: $showHistory) {
            HistoryScreen(fridgeId: fridgeId)
        }
        
        .sheet(isPresented: $showMenu) {
            
            NavigationView {   // ✅ ADD THIS
                
                VStack(spacing: 20) {
                    
                    Text("Menu")
                        .font(.title2)
                        .bold()
                        .padding(.top)
                    
                    NavigationLink {
                        JoinFridgeScreen(userId: userId)
                    } label: {
                        Text("Join Fridge")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green.opacity(0.2))
                            .cornerRadius(10)
                    }
                    
                    NavigationLink {
                        CreateFridgeScreen(userId: userId)
                    } label: {
                        Text("Create Fridge")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange.opacity(0.2))
                            .cornerRadius(10)
                    }
                    
                    Spacer()
                }
                .padding()
                .navigationTitle("Menu")   // optional
            }
        }
    }
    
    func tabTitle() -> String {
        switch selectedTab {
        case 0: return "My Fridge Items"
        case 1: return "Shopping List"
        case 2: return "Recipes"
        case 3: return "Fridge Users"
        default: return ""
        }
    }
}

