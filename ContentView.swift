import SwiftUI

struct ContentView: View {
    @ObservedObject var store: TaskStore
    @State private var newTaskTitle = ""
    @FocusState private var isTaskFieldFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 12) {
                        TextField("Add a task", text: $newTaskTitle)
                            .focused($isTaskFieldFocused)
                            .submitLabel(.done)
                            .onSubmit(addTask)

                        Button(action: addTask) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                        .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .accessibilityLabel("Save task")
                    }
                }

                Section("Today · \(store.tasks.count)") {
                    if store.tasks.isEmpty {
                        ContentUnavailableView("No tasks yet", systemImage: "checklist", description: Text("Add a task above to get started."))
                    } else {
                        ForEach(store.tasks) { task in
                            TaskRow(task: task, store: store)
                        }
                        .onDelete(perform: store.deleteTasks)
                    }
                }
            }
            .navigationTitle("Daily Tasks")
            .toolbar { EditButton() }
        }
    }

    private func addTask() {
        store.addTask(title: newTaskTitle)
        newTaskTitle = ""
        isTaskFieldFocused = false
    }
}

private struct TaskRow: View {
    let task: DailyTask
    @ObservedObject var store: TaskStore

    var body: some View {
        Button { store.toggleCompletion(for: task) } label: {
            HStack(spacing: 12) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(task.isCompleted ? .green : .secondary)
                    .font(.title3)
                Text(task.title)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(task.isCompleted ? "Completed" : "Pending"): \(task.title)")
        .accessibilityHint("Double tap to change completion status")
    }
}
