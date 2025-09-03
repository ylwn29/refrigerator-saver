import SwiftUI

struct MealItemView: View {
    let itemName: String
    var color: Color = .blue // Default to blue if no color is provided
    var onRemove: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 4) {
            Text(itemName)
            
            if let onRemove = onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.white.opacity(0.7))
                }
            }
        }
        .font(.subheadline)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(color.opacity(0.8)) // Use the color parameter here
        .foregroundColor(.white)
        .cornerRadius(8)
    }
}
