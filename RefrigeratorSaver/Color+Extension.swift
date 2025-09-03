import SwiftUI

// By defining our colors this way, they will look the same
// regardless of whether the user is in Light or Dark Mode.
extension Color {
    static let theme = ColorTheme()
}

struct ColorTheme {
    let lightGreen = Color("LightGreen")
    let lightBlue = Color("LightBlue")
    let lightPurple = Color("LightPurple")
    let lightOrange = Color("LightOrange")
    let lightYellow = Color("LightYellow")
    let lightGray = Color("LightGray")
    let componentBackground = Color("ComponentBackground")
}
