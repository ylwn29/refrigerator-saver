import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: InventoryViewModel
    @State private var newSectionName: String = ""
    
    // State to control showing the "cannot delete" alert.
    @State private var showingAlert = false
    
    // A list of common, predefined sections for the user to add.
    let commonSections = ["Top Shelf", "Middle Shelf", "Bottom Shelf", "Crisper Drawer", "Meat Drawer", "Door", "Freezer"]

    var body: some View {
        NavigationView {
            ZStack {
                GradientBackgroundView(colors: [Color.theme.lightGray, Color.theme.lightGray])
                
                Form {
                    Section(header: Text("Add Custom Section")) {
                        HStack {
                            TextField("", text: $newSectionName)
                                .placeholder("Example: Left Door Shelf", when: newSectionName.isEmpty)
                            Button("Add") {
                                viewModel.addSection(name: newSectionName)
                                newSectionName = ""
                            }
                            .disabled(newSectionName.isEmpty)
                        }
                    }
                    .listRowBackground(Color.theme.componentBackground)
                    
                    Section(header: Text("Add Common Sections")) {
                        // Filter the list to only show sections the user doesn't already have.
                        ForEach(commonSections.filter { !viewModel.sections.contains($0) }, id: \.self) { section in
                            HStack {
                                Text(section)
                                Spacer()
                                Button(action: { viewModel.addSection(name: section) }) {
                                    Image(systemName: "plus.circle.fill")
                                }
                            }
                        }
                    }
                    .listRowBackground(Color.theme.componentBackground)
                    
                    Section(header: Text("My Sections")) {
                        ForEach(viewModel.sections, id: \.self) { section in
                            Text(section)
                        }
                        .onDelete { indexSet in
                            // Try to delete the section. If it fails, show the alert.
                            if !viewModel.deleteSection(at: indexSet) {
                                showingAlert = true
                            }
                        }
                    }
                    .listRowBackground(Color.theme.componentBackground)
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .alert("Cannot Delete Section", isPresented: $showingAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("You cannot delete a section that still contains food items. Please move or delete the items first.")
            }
        }
    }
}
