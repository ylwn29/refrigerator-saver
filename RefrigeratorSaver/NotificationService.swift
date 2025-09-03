import Foundation
import UserNotifications

class NotificationService {
    
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted.")
            } else if let error = error {
                print(error.localizedDescription)
            }
        }
    }
    
    static func scheduleNotification(for item: FoodItem) {
        let content = UNMutableNotificationContent()
        content.title = "Food Expiring Soon!"
        content.body = "Your \(item.name) is expiring tomorrow. Don't let it go to waste!"
        content.sound = UNNotificationSound.default
        
        // --- THIS IS THE CORRECTED LOGIC ---
        let calendar = Calendar.current
        
        // 1. Get the start of the day for the expiration date to remove time ambiguity.
        let startOfExpirationDay = calendar.startOfDay(for: item.expirationDate)
        
        // 2. Subtract one day to get the correct notification day.
        guard let notificationDay = calendar.date(byAdding: .day, value: -1, to: startOfExpirationDay) else { return }
        
        // 3. Add 9 hours to set the trigger time to 9:00 AM on that day.
        guard let finalTriggerDate = calendar.date(byAdding: .hour, value: 9, to: notificationDay) else { return }
        
        // Only schedule notifications for dates that are in the future.
        if finalTriggerDate > Date() {
            // Get the components from our correctly calculated final date.
            let triggerComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: finalTriggerDate)
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: false)
            let request = UNNotificationRequest(identifier: item.id.uuidString, content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request)
            print("✅ SUCCESS: Notification scheduled for \(item.name) at \(finalTriggerDate)")
        } else {
            print("❌ SKIPPED: The notification date for \(item.name) (\(finalTriggerDate)) is in the past.")
        }
    }
    
    static func cancelNotification(for item: FoodItem) {
        let identifier = item.id.uuidString
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        print("Cancelled notification for \(item.name)")
    }
}

