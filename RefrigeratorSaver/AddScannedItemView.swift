import SwiftUI

struct ScannableItem: Identifiable {
    let id = UUID()
    var name: String
    var expirationDate: Date // This will now be pre-filled by the AI's suggestion
    var section: String
}

struct AddScannedItemsView: View {
    @ObservedObject var viewModel: InventoryViewModel
    @State var itemsToSave: [ScannableItem]
    let sourceImage: UIImage?
    var onSave: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            // A ZStack is used to layer the gradient behind the Form.
            ZStack {
                // Use a neutral gradient for this pop-up view.
                GradientBackgroundView(colors: [Color.theme.lightGray, .white])
                
                Form {
                    Section(header: Text("Confirm Scanned Items")) {
                        ForEach($itemsToSave) { $item in
                            VStack(alignment: .leading, spacing: 8) {
                                TextField("", text: $item.name)
                                    .placeholder("Item Name", when: item.name.isEmpty)
                                    .font(.headline)
                                
                                Text("Added: \(Date(), style: .date)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                DatePicker("Expires", selection: $item.expirationDate, displayedComponents: .date)
                                
                                Picker("Section", selection: $item.section) {
                                    ForEach(viewModel.sections, id: \.self) { Text($0) }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    // Apply our custom light background to the rows in this section.
                    .listRowBackground(Color.theme.componentBackground)
                }
                // This makes the Form's overall background transparent so the gradient shows through.
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Add to Inventory")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save All") {
                        saveItems()
                        onSave()
                        dismiss()
                    }
                }
            }
        }
    }
    
    func saveItems() {
        for item in itemsToSave {
            viewModel.addFoodItem(
                name: item.name,
                purchaseDate: Date(),
                expirationDate: item.expirationDate,
                section: item.section,
                image: sourceImage
            )
        }
    }
}
