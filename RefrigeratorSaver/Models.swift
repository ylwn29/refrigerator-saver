import Foundation
import UIKit

// This struct will act as a single container for all data we want to save.
struct AppData: Codable {
    var foodItems: [FoodItem]
    var sections: [String]
}

struct FoodItem: Identifiable, Codable {
    let id: UUID
    var name: String
    var purchaseDate: Date
    var expirationDate: Date
    var section: String
    var imageID: String?

    init(id: UUID = UUID(), name: String, purchaseDate: Date = Date(), expirationDate: Date, section: String, imageID: String? = nil) {
        self.id = id
        self.name = name
        self.purchaseDate = purchaseDate
        self.expirationDate = expirationDate
        self.section = section
        self.imageID = imageID
    }

    var daysUntilExpiration: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let expiration = calendar.startOfDay(for: expirationDate)
        let components = calendar.dateComponents([.day], from: today, to: expiration)
        return components.day ?? 0
    }
}
