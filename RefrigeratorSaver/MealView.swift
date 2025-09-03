import SwiftUI

struct MealView: View {
    @StateObject private var mealViewModel = MealViewModel()
    @ObservedObject var inventoryViewModel: InventoryViewModel
    @State private var mealNameInput: String = ""
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        NavigationView {
            ZStack {
                GradientBackgroundView(colors: [Color.theme.lightOrange, Color.theme.lightYellow])
                
                ScrollView {
                    // The main VStack no longer needs top padding for the custom title.
                    VStack(alignment: .leading, spacing: 20) {
                        
                        // The custom title Text view has been removed.
                        
                        HStack {
                            TextField("", text: $mealNameInput)
                                .padding().background(Color.white.opacity(0.6)).cornerRadius(10)
                                .focused($isTextFieldFocused)
                                .placeholder("  e.g., Spaghetti Carbonara", when: mealNameInput.isEmpty)
                            
                            Button("Generate") {
                                Task {
                                    isTextFieldFocused = false
                                    await mealViewModel.generateRecipe(for: mealNameInput)
                                    mealNameInput = ""
                                }
                            }
                            .padding().background(Color.blue).foregroundColor(.white).cornerRadius(10)
                            .disabled(mealNameInput.isEmpty)
                        }
                        .padding(.horizontal)
                        .padding(.top) // Add a little padding to the top
                        
                        if !mealViewModel.shoppingList.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Shopping List (Editable)").font(.title2).fontWeight(.semibold)
                                FlexibleGridView(data: mealViewModel.shoppingList) { item in
                                    MealItemView(itemName: item) { mealViewModel.removeIngredient(item) }
                                }
                            }.padding().background(Color.blue.opacity(0.1)).cornerRadius(15).padding(.horizontal)
                            
                            Button(action: { mealViewModel.checkInventory(with: inventoryViewModel.foodItems) }) {
                                Label("Check My Inventory", systemImage: "magnifyingglass")
                                    .font(.headline).foregroundColor(.white).padding().frame(maxWidth: .infinity)
                                    .background(Color.green).cornerRadius(12)
                            }.padding(.horizontal)
                        }
                        
                        if !mealViewModel.missingIngredients.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Missing Ingredients").font(.title2).fontWeight(.semibold)
                                FlexibleGridView(data: mealViewModel.missingIngredients) { MealItemView(itemName: $0, color: .orange) }
                            }.padding().background(Color.orange.opacity(0.1)).cornerRadius(15).padding(.horizontal)
                        }
                        
                        if mealViewModel.showRecipe {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Recipe").font(.title2).fontWeight(.semibold)
                                ForEach(Array(mealViewModel.recipeInstructions.enumerated()), id: \.offset) { index, step in
                                    HStack(alignment: .top) {
                                        Text("\(index + 1).").bold()
                                        Text(step)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading) 
                            .padding()
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(10)
                            .padding(.horizontal)
                        }
                        
                        Spacer()
                    }
                }
                .onTapGesture {
                    isTextFieldFocused = false
                }
                
                if mealViewModel.isLoading { loadingOverlay }
                if let error = mealViewModel.errorMessage { errorOverlay(error) }
            }
            // --- THESE MODIFIERS ARE NOW CORRECT ---
            // We use the standard navigationTitle and let the system handle the bar.
            .navigationTitle("Meal Planner")
        }
    }
    
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack {
                ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white)).scaleEffect(2)
                Text("Generating Recipe...").foregroundColor(.white).padding(.top)
            }
        }
    }
    
    private func errorOverlay(_ message: String) -> some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(spacing: 20) {
                Image(systemName: "exclamationmark.triangle.fill").font(.largeTitle).foregroundColor(.yellow)
                Text(message).foregroundColor(.white).multilineTextAlignment(.center).padding(.horizontal)
                Button("OK") { mealViewModel.errorMessage = nil }.padding(.horizontal, 20).padding(.vertical, 10).background(Color.white).foregroundColor(.black).cornerRadius(10)
            }.padding(30).background(Color.black.opacity(0.8)).cornerRadius(20)
        }
    }
}

// MARK: - Helper Views

struct FlexibleGridView<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let data: Data
    let content: (Data.Element) -> Content
    @State private var totalHeight: CGFloat = .zero

    var body: some View {
        VStack {
            GeometryReader { geometry in
                self.generateContent(in: geometry)
            }
        }
        .frame(height: totalHeight)
    }

    private func generateContent(in g: GeometryProxy) -> some View {
        var width = CGFloat.zero
        var height = CGFloat.zero
        return ZStack(alignment: .topLeading) {
            ForEach(self.data, id: \.self) { item in
                self.content(item)
                    .padding([.horizontal, .vertical], 4)
                    .alignmentGuide(.leading, computeValue: { d in
                        if (abs(width - d.width) > g.size.width) {
                            width = 0
                            height -= d.height
                        }
                        let result = width
                        if item == self.data.last! {
                            width = 0
                        } else {
                            width -= d.width
                        }
                        return result
                    })
                    .alignmentGuide(.top, computeValue: {d in
                        let result = height
                        if item == self.data.last! {
                            height = 0
                        }
                        return result
                    })
            }
        }.background(viewHeightReader($totalHeight))
    }

    private func viewHeightReader(_ binding: Binding<CGFloat>) -> some View {
        return GeometryReader { geometry -> Color in
            let rect = geometry.frame(in: .local)
            DispatchQueue.main.async {
                binding.wrappedValue = rect.size.height
            }
            return .clear
        }
    }
}
