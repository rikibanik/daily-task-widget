import SwiftUI

@main
struct DailyTasksApp: App {
    @StateObject private var store = TaskStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }
    }
}
