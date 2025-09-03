import Foundation
import UIKit

// --- THIS STRUCT IS NOW CORRECTED ---
// The 'recipe' property is now correctly defined as an array of strings.
struct RecipeData: Decodable {
    let ingredients: [String]
    let recipe: [String]
}

struct AnalyzedFoodItem: Decodable, Hashable {
    let name: String
    let shelfLife: Int
}

class AIService {
    
    private let apiKey = "YOUR_GEMINI_API_KEY_HERE"
    private let apiURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash-latest:generateContent"

    // MARK: - Public Functions

    func getRecipe(for mealName: String) async -> Result<RecipeData, Error> {
        let prompt = "Provide a recipe for \(mealName). Respond ONLY with a valid JSON object. The object should contain two keys: \"ingredients\" (an array of single-noun strings for each ingredient, excluding quantities or descriptions, e.g., [\"Chicken\", \"Onion\", \"Garlic\"]) and \"recipe\" (an array of strings, where each string is a single step in the cooking instructions)."
        
        let requestBody = createRequestBody(prompt: prompt)
        
        return await performRequest(requestBody: requestBody) { data in
            let decodedResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)
            if let recipeData = decodedResponse.recipeData {
                return .success(recipeData)
            } else {
                return .failure(AIError.parsingFailed)
            }
        }
    }
    
    func analyzeImageForFood(_ image: UIImage) async -> Result<[AnalyzedFoodItem], Error> {
        guard let base64Image = image.toBase64() else { return .failure(AIError.imageConversionFailed) }
        let prompt = "Analyze the image and identify all food items. Respond ONLY with a valid JSON object containing a single key \"foodItems\" which is an array of objects. Each object should have two keys: \"name\" (a string) and \"shelfLife\" (an integer representing the average refrigerator shelf life in days). Example: {\"foodItems\": [{\"name\": \"Apple\", \"shelfLife\": 14}, {\"name\": \"Milk\", \"shelfLife\": 7}]}"
        let requestBody = createRequestBody(prompt: prompt, image: base64Image)
        return await performRequest(requestBody: requestBody) { data in
            let decodedResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)
            if let foodItems = decodedResponse.foodItems {
                return .success(foodItems)
            } else {
                return .failure(AIError.parsingFailed)
            }
        }
    }
    
    // MARK: - Private Generic Request Logic
    private func performRequest<T>(requestBody: GeminiRequest, responseHandler: (Data) throws -> Result<T, Error>) async -> Result<T, Error> {
        guard let jsonData = try? JSONEncoder().encode(requestBody) else { return .failure(AIError.jsonEncodingFailed) }
        guard let url = URL(string: apiURL + "?key=\(apiKey)") else { return .failure(AIError.invalidURL) }
        do {
            let (data, response) = try await URLSession.shared.data(for: createRequest(url: url, jsonData: jsonData))
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                let errorResponse = try JSONDecoder().decode(GeminiErrorResponse.self, from: data)
                return .failure(AIError.apiError(message: errorResponse.error.message))
            }
            return try responseHandler(data)
        } catch {
            return .failure(error)
        }
    }

    private func createRequest(url: URL, jsonData: Data) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"; request.httpBody = jsonData
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        return request
    }
    
    private func createRequestBody(prompt: String, image: String? = nil) -> GeminiRequest {
        var parts: [RequestPart] = [RequestPart(text: prompt)]
        if let image = image { parts.append(RequestPart(inlineData: ImageData(mimeType: "image/jpeg", data: image))) }
        return GeminiRequest(contents: [RequestContent(parts: parts)])
    }
}

// MARK: - API Data Structures
struct GeminiRequest: Codable { let contents: [RequestContent] }
struct RequestContent: Codable { let parts: [RequestPart] }
struct RequestPart: Codable {
    let text: String?; let inlineData: ImageData?
    init(text: String) { self.text = text; self.inlineData = nil }
    init(inlineData: ImageData) { self.text = nil; self.inlineData = inlineData }
}
struct ImageData: Codable { let mimeType: String; let data: String }

struct GeminiResponse: Decodable {
    struct Candidate: Decodable {
        struct Content: Decodable {
            struct Part: Decodable { let text: String }
            let parts: [Part]
        }
        let content: Content
    }
    let candidates: [Candidate]
    var rawText: String? { return candidates.first?.content.parts.first?.text }
    
    private func cleanJsonString(from text: String) -> String {
        return text.replacingOccurrences(of: "```json\n", with: "").replacingOccurrences(of: "```", with: "")
    }

    var foodItems: [AnalyzedFoodItem]? {
        guard let text = self.rawText else { return nil }
        let cleanedText = cleanJsonString(from: text)
        struct FoodResponse: Decodable { let foodItems: [AnalyzedFoodItem] }
        guard let data = cleanedText.data(using: .utf8), let response = try? JSONDecoder().decode(FoodResponse.self, from: data) else { return nil }
        return response.foodItems
    }
    
    var recipeData: RecipeData? {
        guard let text = self.rawText else { return nil }
        let cleanedText = cleanJsonString(from: text)
        guard let data = cleanedText.data(using: .utf8), let response = try? JSONDecoder().decode(RecipeData.self, from: data) else { return nil }
        return response
    }
}

struct GeminiErrorResponse: Decodable { let error: GeminiErrorDetail }
struct GeminiErrorDetail: Decodable { let code: Int; let message: String; let status: String }

enum AIError: Error, LocalizedError {
    case invalidURL, imageConversionFailed, jsonEncodingFailed, parsingFailed
    case apiError(message: String)
    var errorDescription: String? {
        switch self {
        case .apiError(let message): return message; default: return "An internal error occurred."
        }
    }
}

extension UIImage {
    func toBase64() -> String? {
        let renderer = UIGraphicsImageRenderer(size: self.size)
        let standardImage = renderer.image { _ in self.draw(in: CGRect(origin: .zero, size: self.size)) }
        let scaledImage = standardImage.resized(to: CGSize(width: 1024, height: 1024))
        return scaledImage.jpegData(compressionQuality: 0.7)?.base64EncodedString()
    }
    func resized(to newSize: CGSize) -> UIImage {
        let ratio = min(newSize.width / self.size.width, newSize.height / self.size.height)
        let resizedSize = CGSize(width: self.size.width * ratio, height: self.size.height * ratio)
        let renderer = UIGraphicsImageRenderer(size: resizedSize)
        return renderer.image { _ in self.draw(in: CGRect(origin: .zero, size: resizedSize)) }
    }
}

