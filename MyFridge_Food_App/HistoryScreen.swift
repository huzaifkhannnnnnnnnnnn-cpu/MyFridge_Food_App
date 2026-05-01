//
//  HistoryScreen.swift
//  MyFridge_Food_App
//
//  Created by MacBook Pro on 16/04/2026.
//
import SwiftUI

struct HistoryScreen: View {
    
    let fridgeId: Int
    
    @State private var logs: [ActivityLog] = []
    @State private var isLoading = true
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGray6).ignoresSafeArea()
                
                if isLoading {
                    ProgressView()
                }
                else if logs.isEmpty {
                    Text("No history found 😔")
                        .foregroundColor(.gray)
                }
                else {
                    List(logs, id: \.logId) { log in
                        
                        HStack(spacing: 12) {
                            
                            Circle()
                                .fill(getColor(log))
                                .frame(width: 45, height: 45)
                                .overlay(
                                    Image(systemName: getIcon(log))
                                        .foregroundColor(.white)
                                )
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(log.itemName)
                                    .font(.headline)
                                
                                Text("\(log.actionType) • Qty: \(log.quantity)")
                                    .font(.subheadline)
                                    .foregroundColor(getColor(log))
                                
                                Text(log.description)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                Text(formatDate(log.actionDate))
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                            
                            Spacer()
                        }
                        .padding(.vertical, 6)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Activity History")
            .onAppear {
                fetchHistory()
            }
        }
    }
    
    func fetchHistory() {
        isLoading = true

        Task {
            do {
                let data = try await ApiService.shared.getActivityLogs(fridgeId: fridgeId)

                print("RAW HISTORY:", data) // 🔥 check

                let mapped = data.map { ActivityLog(dict: $0) }

                await MainActor.run {
                    self.logs = mapped
                    self.isLoading = false
                }

            } catch {
                print("ERROR:", error)
                await MainActor.run {
                    self.logs = []
                    self.isLoading = false
                }
            }
        }
    }
    
    func getIcon(_ log: ActivityLog) -> String {

        let type = log.actionType.lowercased()

        if type.contains("add") {
            return "plus.circle"
        }
        else if type.contains("update") {
            return "pencil"
        }
        else if type.contains("delete") {
            return "trash"
        }
        else if type.contains("consume") {
            return "fork.knife"
        }
        else {
            return "info.circle"
        }
    }
    
    func getColor(_ log: ActivityLog) -> Color {

        let type = log.actionType.lowercased()

        if type.contains("add") {
            return .green
        }
        else if type.contains("update") {
            return .blue
        }
        else if type.contains("delete") {
            return .red
        }
        else if type.contains("consume") {
            return .orange
        }
        else {
            return .gray
        }
    }
    
    
    func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "dd/MM/yyyy HH:mm"
        return f.string(from: date)
    }
}
