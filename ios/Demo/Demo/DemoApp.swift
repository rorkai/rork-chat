import RorkChat
import SwiftUI

/// Opens the demo in a single window.
@main
struct DemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentUnavailableView(
                "No scenarios yet",
                systemImage: "bubble.left.and.text.bubble.right",
                description: Text("Each kind of chat gets a scenario here as the library grows.")
            )
        }
    }
}
