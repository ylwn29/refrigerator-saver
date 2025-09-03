import SwiftUI

struct AppMain: View {
    @StateObject private var viewModel = InventoryViewModel()

    var body: some View {
        TabView {
            // Pass the viewModel to the ScanView
            ScanView(inventoryViewModel: viewModel)
                .tabItem {
                    Image(systemName: "camera.viewfinder")
                    Text("Scan")
                }

            InventoryView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "list.bullet.rectangle.portrait")
                    Text("Inventory")
                }

            MealView(inventoryViewModel: viewModel)
                .tabItem {
                    Image(systemName: "fork.knife")
                    Text("Meal")
                }

            SettingsView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
        }
    }
}
