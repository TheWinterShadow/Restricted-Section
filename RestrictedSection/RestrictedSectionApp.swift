import SwiftUI
import SwiftData

@main
struct RestrictedSectionApp: App {
    let container: ModelContainer

    init() {
        container = try! ModelContainer(for: Book.self)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(container)
                .task {
                    let service = BackfillService(modelContainer: container)
                    await service.runIfNeeded()
                }
        }
    }
}
