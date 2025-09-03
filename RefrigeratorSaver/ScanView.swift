import SwiftUI

// Add an extension to make UIImagePickerController.SourceType identifiable,
// which is required for the .sheet(item:) modifier.
extension UIImagePickerController.SourceType: Identifiable {
    public var id: Int {
        rawValue
    }
}

struct ScanView: View {
    @ObservedObject var inventoryViewModel: InventoryViewModel
    @State private var selectedImage: UIImage?
    // --- THIS IS THE NEW, COMBINED STATE VARIABLE ---
    // It will be nil by default. When we set it to .camera or .photoLibrary, the sheet will appear.
    @State private var pickerSourceType: UIImagePickerController.SourceType?
    @State private var identifiedItems: [AnalyzedFoodItem] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var isConfirmationSheetShowing = false
    private let aiService = AIService()

    var body: some View {
        NavigationView {
            ZStack {
                GradientBackgroundView(colors: [Color.theme.lightBlue, Color.theme.lightPurple])
                
                // The main body is now much simpler.
                ScrollView {
                    VStack(spacing: 20) {
                        // The main content area
                        mainContent
                        
                        // The list of identified items
                        if !identifiedItems.isEmpty {
                            identifiedItemsList
                        }
                        
                        // The action buttons at the bottom
                        actionButtons
                    }
                }
                
                if isLoading { loadingOverlay }
                if let error = errorMessage { errorOverlay(error) }
            }
            .navigationTitle("Fridge Scan")
            // It now listens to our new sourceType state variable.
            // The sheet will only be created when sourceType is not nil.
            .sheet(item: $pickerSourceType) { sourceType in
                ImagePicker(sourceType: sourceType, selectedImage: $selectedImage)
            }
            .sheet(isPresented: $isConfirmationSheetShowing) {
                let scannableItems = identifiedItems.map { item -> ScannableItem in
                    let expiration = Calendar.current.date(byAdding: .day, value: item.shelfLife, to: Date()) ?? Date()
                    return ScannableItem(name: item.name, expirationDate: expiration, section: inventoryViewModel.sections.first ?? "General")
                }
                AddScannedItemsView(viewModel: inventoryViewModel, itemsToSave: scannableItems, sourceImage: selectedImage) {
                    self.selectedImage = nil
                    self.identifiedItems = []
                }
            }
        }
    }
    
    // MARK: - Extracted View Components
    
    // This computed property holds the logic for showing either the
    // placeholder or the selected image.
    @ViewBuilder
    private var mainContent: some View {
        if let image = selectedImage {
            Image(uiImage: image)
                .resizable().scaledToFit().cornerRadius(12)
                .padding().shadow(radius: 5)
        } else {
            VStack {
                Image("fridge-illustration")
                    .resizable().scaledToFit().frame(width: 250, height: 250)
                Text("What's in your fridge today?")
                    .font(.title2).fontWeight(.semibold).padding(.top)
            }
            .frame(minHeight: 300)
            .padding(.top, 50) // Add some padding to push it down
        }
    }
    
    // The list of identified items is now its own clean component.
    private var identifiedItemsList: some View {
        VStack(alignment: .leading) {
            Text("Identified Food (Editable)").font(.headline).padding(.horizontal)
            ForEach(identifiedItems, id: \.self) { item in
                HStack {
                    Text(item.name)
                    Spacer()
                    Button(action: { removeItem(item) }) {
                        Image(systemName: "xmark.circle.fill").foregroundColor(.gray)
                    }
                }.padding().background(Color.theme.componentBackground).cornerRadius(8)
            }
        }.padding(.horizontal)
    }
    
    // The actionButtons view is updated to use the new state variable.
    private var actionButtons: some View {
        VStack(spacing: 15) {
            if !identifiedItems.isEmpty {
                Button(action: { isConfirmationSheetShowing = true }) {
                    Label("Save to Inventory", systemImage: "square.and.arrow.down").font(.headline).foregroundColor(.white).padding().frame(maxWidth: .infinity).background(Color.orange).cornerRadius(12)
                }
            }
            HStack(spacing: 15) {
                // This button now just sets the sourceType to .camera
                Button(action: { self.pickerSourceType = .camera }) {
                    Label("Camera", systemImage: "camera.fill").font(.headline).foregroundColor(.white).padding().frame(maxWidth: .infinity).background(Color.blue).cornerRadius(12)
                }
                // This button now just sets the sourceType to .photoLibrary
                Button(action: { self.pickerSourceType = .photoLibrary }) {
                    Label("Upload", systemImage: "photo.on.rectangle.angled").font(.headline).foregroundColor(.white).padding().frame(maxWidth: .infinity).background(Color.green).cornerRadius(12)
                }
            }
            Button(action: analyzeImage) {
                Label("Analyze Image", systemImage: "sparkles").font(.headline).foregroundColor(.white).padding().frame(maxWidth: .infinity).background(Color.orange).cornerRadius(12)
            }.disabled(selectedImage == nil || isLoading)
        }.padding()
    }
    
    private func removeItem(_ itemToRemove: AnalyzedFoodItem) {
        identifiedItems.removeAll { $0.name == itemToRemove.name }
    }
    
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack {
                ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white)).scaleEffect(2)
                Text("Analyzing...").foregroundColor(.white).padding(.top)
            }
        }
    }
    
    private func errorOverlay(_ message: String) -> some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(spacing: 20) {
                Image(systemName: "exclamationmark.triangle.fill").font(.largeTitle).foregroundColor(.yellow)
                Text(message).foregroundColor(.white).multilineTextAlignment(.center).padding(.horizontal)
                Button("OK") { errorMessage = nil }.padding(.horizontal, 20).padding(.vertical, 10).background(Color.white).foregroundColor(.black).cornerRadius(10)
            }.padding(30).background(Color.black.opacity(0.8)).cornerRadius(20)
        }
    }
    
    private func analyzeImage() {
        guard let image = selectedImage else { return }
        isLoading = true
        identifiedItems = []
        errorMessage = nil
        Task {
            let result = await aiService.analyzeImageForFood(image)
            await MainActor.run {
                isLoading = false
                switch result {
                case .success(let foodItems):
                    if foodItems.isEmpty {
                        self.errorMessage = "No food items were found in the image. Please try a different picture."
                    } else {
                        self.identifiedItems = foodItems
                    }
                case .failure(let error):
                    self.errorMessage = "Error: \(error.localizedDescription)"
                }
            }
        }
    }
}
