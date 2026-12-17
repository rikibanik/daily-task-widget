import SwiftUI
import WidgetKit

private struct TasksEntry: TimelineEntry {
    let date: Date
    let tasks: [DailyTask]
}

private struct TasksProvider: TimelineProvider {
    func placeholder(in context: Context) -> TasksEntry {
        TasksEntry(date: .now, tasks: [DailyTask(title: "Plan the day"), DailyTask(title: "Review priorities", isCompleted: true)])
    }

    func getSnapshot(in context: Context, completion: @escaping (TasksEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TasksEntry>) -> Void) {
        let entry = makeEntry()
        let nextUpdate = Calendar.current.nextDate(after: .now, matching: DateComponents(hour: 0, minute: 5), matchingPolicy: .nextTime) ?? .now.addingTimeInterval(60 * 60)
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func makeEntry() -> TasksEntry {
        let today = SharedTaskStorage.loadTasks()
            .filter { Calendar.current.isDateInToday($0.createdAt) }
            .sorted { $0.createdAt < $1.createdAt }
        return TasksEntry(date: .now, tasks: today)
    }
}

private struct TasksWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: TasksEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today's Tasks")
                .font(.headline)
                .lineLimit(1)
            if entry.tasks.isEmpty {
                Text("No tasks yet")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
            } else {
                ForEach(visibleTasks) { task in
                    HStack(spacing: 6) {
                        Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(task.isCompleted ? .green : .secondary)
                        Text(task.title)
                            .strikethrough(task.isCompleted)
                            .foregroundStyle(task.isCompleted ? .secondary : .primary)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .font(.caption)
                }
                if entry.tasks.count > visibleTasks.count {
                    Text("+\(entry.tasks.count - visibleTasks.count) more")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
        .padding()
        .containerBackground(.background, for: .widget)
        .widgetURL(URL(string: "dailytasks://tasks"))
    }

    private var visibleTasks: [DailyTask] {
        Array(entry.tasks.prefix(family == .systemSmall ? 3 : 6))
    }
}

@main
struct DailyTasksWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DailyTasksWidget", provider: TasksProvider()) { entry in
            TasksWidgetView(entry: entry)
        }
        .configurationDisplayName("Daily Tasks")
        .description("See today's completed and pending tasks.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
