import SwiftUI

struct InventoryView: View {
    @ObservedObject var viewModel: InventoryViewModel
    @State private var isShowingAddFoodView = false

    var body: some View {
        NavigationView {
            ZStack {
                GradientBackgroundView(colors: [Color.theme.lightGreen, Color.theme.lightBlue])
                
                // The main body is now much simpler. It just displays the list.
                inventoryList
            }
            .navigationTitle("My Inventory")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { isShowingAddFoodView = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddFoodView) {
                AddFoodView(viewModel: viewModel)
            }
        }
    }
    
    // MARK: - Extracted View Components
    
    // This new computed property contains the complex List logic,
    // making it easier for the compiler to process.
    private var inventoryList: some View {
        List {
            ForEach(viewModel.sections, id: \.self) { section in
                let sectionItems = viewModel.foodItems.filter { $0.section == section }
                
                if !sectionItems.isEmpty {
                    Section(header: Text(section).font(.title2).fontWeight(.bold).foregroundColor(Color.black.opacity(0.8))) {
                        
                        ForEach(sectionItems.sorted(by: { $0.daysUntilExpiration < $1.daysUntilExpiration })) { item in
                            if let index = viewModel.foodItems.firstIndex(where: { $0.id == item.id }) {
                                NavigationLink(destination: FoodDetailView(item: $viewModel.foodItems[index], onSave: { updatedItem in
                                    viewModel.updateItem(updatedItem)
                                })) {
                                    InventoryRowView(item: item)
                                }
                            }
                        }
                        .onDelete { indexSet in
                            let sortedItems = sectionItems.sorted(by: { $0.daysUntilExpiration < $1.daysUntilExpiration })
                            let itemsToDelete = indexSet.map { sortedItems[$0] }
                            viewModel.deleteFoodItem(from: itemsToDelete)
                        }

                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            }
        }
        .listStyle(PlainListStyle())
        .scrollContentBackground(.hidden)
    }
}
