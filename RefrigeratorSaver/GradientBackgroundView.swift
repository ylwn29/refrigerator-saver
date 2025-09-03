import SwiftUI

struct GradientBackgroundView: View {
    // This property allows us to pass in any set of colors.
    let colors: [Color]

    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: colors),
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}
