import SwiftUI
import SwiftData

@main
struct RestrictedSectionApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Book.self)
    }
}
