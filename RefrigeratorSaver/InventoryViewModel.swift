import Foundation
import SwiftUI

class InventoryViewModel: ObservableObject {
    
    // The @Published property is now the entire AppData object.
    // This single source of truth holds both food items and sections.
    @Published var appData: AppData {
        didSet {
            // Any change to the appData object (adding/deleting items or sections)
            // will automatically trigger a save to the device's storage.
            DataService.saveAppData(appData)
        }
    }
    
    init() {
        // When the app launches, the ViewModel is created and immediately
        // loads any previously saved data from the device.
        self.appData = DataService.loadAppData()
    }
    
    // MARK: - Computed Properties for Easy Access
    
    // These are convenient helpers so that our views can access the data
    // without needing to know about the 'appData' container.
    var foodItems: [FoodItem] {
        get { appData.foodItems }
        set { appData.foodItems = newValue }
    }
    
    var sections: [String] {
        get { appData.sections }
        set { appData.sections = newValue }
    }
    var groupedItems: [String: [FoodItem]] { Dictionary(grouping: appData.foodItems, by: { $0.section }) }
    
    // MARK: - Functions (Intents)
    
    // Adds a new food item to the list.
    func addFoodItem(name: String, purchaseDate: Date, expirationDate: Date, section: String, image: UIImage?) {
        var imageID: String? = nil
        if let image = image {
            let newID = UUID().uuidString
            DataService.saveImage(image, with: newID)
            imageID = newID
        }
        let newItem = FoodItem(name: name, purchaseDate: purchaseDate, expirationDate: expirationDate, section: section, imageID: imageID)
        appData.foodItems.append(newItem)
        NotificationService.scheduleNotification(for: newItem)
    }
    
    // Updates an existing food item (e.g., when edited from the detail view).
    func updateItem(_ item: FoodItem) {
        if let index = appData.foodItems.firstIndex(where: { $0.id == item.id }) {
            appData.foodItems[index] = item
            NotificationService.cancelNotification(for: item)
            NotificationService.scheduleNotification(for: item)
        }
    }
    
    // Deletes one or more food items.
    func deleteFoodItem(from itemsToDelete: [FoodItem]) {
        for item in itemsToDelete {
            if let imageID = item.imageID {
                DataService.deleteImage(with: imageID)
            }
            NotificationService.cancelNotification(for: item)
        }
        appData.foodItems.removeAll { item in itemsToDelete.contains(where: { $0.id == item.id }) }
    }
    
    // Adds a new custom section.
    func addSection(name: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty, !appData.sections.contains(trimmedName) else { return }
        appData.sections.append(trimmedName)
    }
    
    // Deletes a section, but only if it's empty.
    // Returns a boolean indicating if the deletion was successful.
    func deleteSection(at offsets: IndexSet) -> Bool {
        let sectionsToDelete = offsets.map { appData.sections[$0] }
        for section in sectionsToDelete {
            // Check if any food item is currently using this section.
            if appData.foodItems.contains(where: { $0.section == section }) {
                // If an item is found, prevent the deletion and return false.
                return false
            }
        }
        // If all checks pass, remove the sections from the list.
        appData.sections.remove(atOffsets: offsets)
        return true
    }
}

