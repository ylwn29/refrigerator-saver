import SwiftUI

struct InventoryRowView: View {
    let item: FoodItem

    var body: some View {
        HStack(spacing: 12) {
            // Side color bar indicates how close the item is to expiring.
            Capsule()
                .fill(expirationColor)
                .frame(width: 6, height: 50)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.headline)
                HStack {
                    Image(systemName: "calendar")
                    // This now displays the purchase date as requested.
                    Text(item.purchaseDate, style: .date)
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // The status pill on the right. Tapping this row will
            // navigate to the detail view.
            Text(expirationText)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(expirationColor)
                .clipShape(Capsule())
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.theme.componentBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Helper Properties for UI Logic
    
    // Determines the color based on the expiration date.
    var expirationColor: Color {
        if item.daysUntilExpiration <= 3 {
            return .orange
        } else if item.daysUntilExpiration <= 7 {
            return .green
        } else {
            return .blue
        }
    }
    
    // Determines the text to show in the status pill.
    var expirationText: String {
        if item.daysUntilExpiration < 0 {
            return "Expired"
        } else if item.daysUntilExpiration == 0 {
            return "Expires Today"
        } else if item.daysUntilExpiration == 1 {
            return "1 day left"
        } else {
            return "\(item.daysUntilExpiration) days left"
        }
    }
}
