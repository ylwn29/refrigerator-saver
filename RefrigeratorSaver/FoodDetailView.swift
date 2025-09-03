import SwiftUI

struct FoodDetailView: View {
    // A binding allows this view to modify the original item directly.
    @Binding var item: FoodItem
    
    // To save changes back to the ViewModel.
    var onSave: (FoodItem) -> Void
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        Form {
            Section {
                // Show the saved image if it exists.
                if let imageID = item.imageID, let uiImage = DataService.loadImage(with: imageID) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(12)
                } else {
                    // Placeholder if no image was saved.
                    Image(systemName: "photo.fill")
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(12)
                        .foregroundColor(.gray.opacity(0.3))
                        .padding()
                }
            }
            
            Section("Details") {
                TextField("", text: $item.name)
                    .placeholder("Item Name", when: item.name.isEmpty)
                DatePicker("Purchased", selection: $item.purchaseDate, displayedComponents: .date)
                DatePicker("Expires", selection: $item.expirationDate, displayedComponents: .date)
            }
            
            Section("Status") {
                Text("Days Left: \(item.daysUntilExpiration)")
            }
        }
        .navigationTitle("Edit Item")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    onSave(item)
                    dismiss()
                }
            }
        }
    }
}
