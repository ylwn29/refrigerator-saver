import SwiftUI

struct AddFoodView: View {
    @ObservedObject var viewModel: InventoryViewModel
    @Environment(\.dismiss) var dismiss

    @State private var name: String = ""
    @State private var expirationDate: Date = Date()
    @State private var section: String
    
    init(viewModel: InventoryViewModel) {
        self.viewModel = viewModel
        self._section = State(initialValue: viewModel.sections.first ?? "General")
    }

    var body: some View {
        NavigationView {
            ZStack {
                // Use a neutral gradient for this pop-up view.
                GradientBackgroundView(colors: [Color.theme.lightGray, .white])
                
                Form {
                    Section(header: Text("Food Details")) {
                        TextField("", text: $name)
                            .placeholder("Food Name (e.g., Apples)", when: name.isEmpty)
                        
                        Text("Added: \(Date(), style: .date)")
                            .foregroundColor(.secondary)
                        
                        DatePicker("Expires", selection: $expirationDate, displayedComponents: .date)
                        
                        Picker("Section", selection: $section) {
                            ForEach(viewModel.sections, id: \.self) {
                                Text($0)
                            }
                        }
                    }
                    // Apply our custom light background to the rows in this section.
                    .listRowBackground(Color.theme.componentBackground)
                }
                // This makes the Form's overall background transparent so the gradient shows through.
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Add New Food")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        // --- THIS IS THE CORRECTED FUNCTION CALL ---
                        viewModel.addFoodItem(
                            name: name,
                            purchaseDate: Date(), // Pass today's date
                            expirationDate: expirationDate,
                            section: section,
                            image: nil
                        )
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
