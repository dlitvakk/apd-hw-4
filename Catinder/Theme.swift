import SwiftUI

/// Pink look shared by both screens.
enum Theme {
    static let pink = Color(red: 1.0, green: 0.2, blue: 0.55)
    static let softPink = Color(red: 1.0, green: 0.2, blue: 0.55).opacity(0.12)

    static var background: some View {
        LinearGradient(
            colors: [pink.opacity(0.22), pink.opacity(0.05)],
            startPoint: .top, endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}
