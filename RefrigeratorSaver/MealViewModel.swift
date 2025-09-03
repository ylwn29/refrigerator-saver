import Foundation
import Combine

@MainActor
class MealViewModel: ObservableObject {
    
    @Published var shoppingList: [String] = []
    @Published var missingIngredients: [String] = []
    @Published var recipeInstructions: [String] = [] // Now an array of strings
    
    // New state to control when the recipe is shown.
    @Published var showRecipe = false
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let aiService = AIService()
    
    func generateRecipe(for meal: String) async {
        guard !meal.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        isLoading = true
        clearResults()
        
        let result = await aiService.getRecipe(for: meal)
        
        isLoading = false
        
        switch result {
        case .success(let recipeData):
            self.shoppingList = recipeData.ingredients
            self.recipeInstructions = recipeData.recipe
        case .failure(let error):
            self.errorMessage = error.localizedDescription
        }
    }
    
    func checkInventory(with currentFoodItems: [FoodItem]) {
        let inventoryNames = currentFoodItems.map { $0.name.lowercased() }
        self.missingIngredients = shoppingList.filter { ingredient in
            let simpleIngredient = ingredient.lowercased().components(separatedBy: " ").first ?? ""
            return !inventoryNames.contains(where: { $0.contains(simpleIngredient) })
        }
        // Show the recipe now.
        self.showRecipe = true
    }
    
    func removeIngredient(_ ingredient: String) {
        shoppingList.removeAll { $0 == ingredient }
    }
    
    private func clearResults() {
        self.shoppingList = []
        self.missingIngredients = []
        self.recipeInstructions = []
        self.errorMessage = nil
        self.showRecipe = false // Reset visibility
    }
}
