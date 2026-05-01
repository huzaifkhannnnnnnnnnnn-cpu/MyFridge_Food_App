import Foundation

struct ActivityLog {

    let logId: Int
    let userId: Int
    let fridgeId: Int
    let itemId: Int
    let itemName: String
    let actionType: String
    let quantity: Int
    let description: String
    let actionDate: Date

    init(dict: [String: Any]) {

        func int(_ key: String) -> Int {
            if let v = dict[key] as? Int { return v }
            if let v = dict[key] as? Double { return Int(v) }
            if let v = dict[key] as? String { return Int(v) ?? 0 }
            return 0
        }

        func str(_ key: String) -> String {
            return dict[key] as? String ?? ""
        }

        self.logId = int("logId")
        self.userId = int("userId")
        self.fridgeId = int("fridgeId")
        self.itemId = int("item_Id")

        self.itemName = dict["itemName"] as? String
            ?? dict["ItemName"] as? String
            ?? "Unknown"

        self.actionType = dict["actionType"] as? String
            ?? dict["ActionType"] as? String
            ?? ""

        self.quantity = int("quantity")

        self.description = dict["description"] as? String
            ?? dict["Description"] as? String
            ?? ""

        let dateStr = dict["actionDate"] as? String
            ?? dict["ActionDate"] as? String
            ?? ""

        let formatter = ISO8601DateFormatter()
        self.actionDate = formatter.date(from: dateStr) ?? Date()
    }
}
