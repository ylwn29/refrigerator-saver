import SwiftUI

@main
struct RefrigeratorSaverApp: App {
    init() {
        // This sets the color for large navigation bar titles.
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor.black.withAlphaComponent(0.8)]
        
        // This sets the color for smaller, inline navigation bar titles.
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.black.withAlphaComponent(0.8)]
    }
    var body: some Scene {
        WindowGroup {
            AppMain()
                .onAppear {
                    // When the app's main view appears for the first time,
                    // request permission to send notifications.
                    NotificationService.requestPermission()
                }
                .foregroundStyle(Color.black.opacity(0.8))
        }
    }
}
