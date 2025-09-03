import Foundation
import UIKit

class DataService {
    private static let fileURL = URL.documentsDirectory.appendingPathComponent("appData.json")
    
    // --- Food Item Persistence ---
    static func loadAppData() -> AppData {
        guard let data = try? Data(contentsOf: fileURL),
              let appData = try? JSONDecoder().decode(AppData.self, from: data) else {
            // If loading fails, return a default AppData object.
            return AppData(foodItems: [], sections: ["Top Shelf", "Crisper Drawer", "Freezer"])
        }
        return appData
    }

    // This function now saves the entire AppData object.
    static func saveAppData(_ appData: AppData) {
        guard let data = try? JSONEncoder().encode(appData) else { return }
        try? data.write(to: fileURL, options: [.atomic, .completeFileProtection])
    }
    
    // --- Image Persistence ---
    private static func imageDirectory() -> URL {
        URL.documentsDirectory.appendingPathComponent("FoodImages")
    }
    
    static func saveImage(_ image: UIImage, with id: String) {
        let directory = imageDirectory()
        if !FileManager.default.fileExists(atPath: directory.path) {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        
        let fileURL = directory.appendingPathComponent("\(id).jpg")
        if let data = image.jpegData(compressionQuality: 0.8) {
            try? data.write(to: fileURL)
        }
    }
    
    static func loadImage(with id: String) -> UIImage? {
        let fileURL = imageDirectory().appendingPathComponent("\(id).jpg")
        guard let data = try? Data(contentsOf: fileURL) else {
            return nil
        }
        return UIImage(data: data)
    }
    
    static func deleteImage(with id: String) {
        let fileURL = imageDirectory().appendingPathComponent("\(id).jpg")
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try? FileManager.default.removeItem(at: fileURL)
        }
    }
}
