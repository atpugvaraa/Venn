//
//  EditTaskView.swift
//  Venn
//

import SwiftUI

struct EditTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @State var task: TaskItem
    let onSave: (TaskItem) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Task", text: $task.task, axis: .vertical)

                ForEach(TaskType.allCases) { type in
                    Toggle(type.question, isOn: Binding(
                        get: { task.answers[type] == true },
                        set: { task.answers[type] = $0 }
                    ))
                }
            }
            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        task.task = task.task.trimmingCharacters(in: .whitespacesAndNewlines)
                        onSave(task)
                        dismiss()
                    }
                    .disabled(task.task.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
