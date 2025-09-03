import SwiftUI

// This extension adds a new `.placeholder()` modifier that we can use on any TextField.
extension View {
    func placeholder(
        _ text: String,
        when shouldShow: Bool,
        alignment: Alignment = .leading
    ) -> some View {
        placeholder(Text(text), when: shouldShow, alignment: alignment)
    }

    func placeholder<Content: View>(
        _ placeholder: Content,
        when shouldShow: Bool,
        alignment: Alignment = .leading
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder
                .opacity(shouldShow ? 1 : 0)
                .foregroundColor(.gray) // Set a consistent, visible gray color
            self
        }
    }
}
