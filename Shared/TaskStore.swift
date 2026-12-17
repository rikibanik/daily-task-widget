import Foundation
import Combine
import WidgetKit
import os

enum SharedTaskStorage {
    static let appGroupIdentifier = "group.com.example.dailytasks"
    static let tasksKey = "dailyTasks"
    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DailyTasks", category: "SharedTaskStorage")

    static var defaults: UserDefaults? { UserDefaults(suiteName: appGroupIdentifier) }

    static func loadTasks() -> [DailyTask] {
        guard let defaults else {
            logger.error("Unable to open shared UserDefaults suite '\(appGroupIdentifier, privacy: .public)'. Check App Group registration and target entitlements.")
            return []
        }
        guard let data = defaults.data(forKey: tasksKey) else { return [] }
        do {
            return try JSONDecoder().decode([DailyTask].self, from: data)
        } catch {
            logger.error("Unable to decode saved tasks: \(String(describing: error), privacy: .public)")
            return []
        }
    }

    static func saveTasks(_ tasks: [DailyTask]) {
        guard let defaults else {
            logger.error("Unable to open shared UserDefaults suite '\(appGroupIdentifier, privacy: .public)'. Check App Group registration and target entitlements.")
            return
        }
        do {
            let data = try JSONEncoder().encode(tasks)
            defaults.set(data, forKey: tasksKey)
        } catch {
            logger.error("Unable to encode tasks for saving: \(String(describing: error), privacy: .public)")
        }
    }
}

@MainActor
final class TaskStore: ObservableObject {
    @Published private(set) var tasks: [DailyTask] = []

    init() {
        tasks = Self.todayTasks(from: SharedTaskStorage.loadTasks())
    }

    func addTask(title: String) {
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTitle.isEmpty else { return }
        tasks.append(DailyTask(title: cleanedTitle))
        persist()
    }

    func toggleCompletion(for task: DailyTask) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isCompleted.toggle()
        persist()
    }

    func deleteTasks(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) where tasks.indices.contains(index) {
            tasks.remove(at: index)
        }
        persist()
    }

    private func persist() {
        SharedTaskStorage.saveTasks(tasks)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static func todayTasks(from tasks: [DailyTask]) -> [DailyTask] {
        tasks.filter { Calendar.current.isDateInToday($0.createdAt) }
            .sorted { $0.createdAt < $1.createdAt }
    }
}
