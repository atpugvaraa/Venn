//
//  AllTasksView.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import SwiftUI

struct AllTasksView: View {
    @Binding var tasks: [TaskItem]
    let onComplete: (TaskItem) -> Void
    let onEdit: (TaskItem) -> Void

    var body: some View {
        if tasks.isEmpty {
            ContentUnavailableView("No tasks yet", systemImage: "circle.dashed")
        } else {
            List {
                ForEach(tasks) { task in
                    TaskCard(task: task, onComplete: { onComplete(task) }, onEdit: { onEdit(task) })
                        .listRowBackground(Color.clear)
                        .swipeActions {
                            Button("Delete", role: .destructive) { delete(task) }
                            Button("Edit") { onEdit(task) }
                        }
                        .contextMenu {
                            Button("Edit", systemImage: "pencil") { onEdit(task) }
                            Button("Delete", systemImage: "trash", role: .destructive) { delete(task) }
                        }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func delete(_ task: TaskItem) {
        withAnimation(.smooth) {
            tasks.removeAll { $0.id == task.id }
        }
    }
}

#Preview {
    @Previewable
    @State var tasks: [TaskItem] = [
        .init(task: "Make the add task sheet", answers: [.passion: true]),
        .init(task: "Make the task item card", answers: [:]),
    ]

    AllTasksView(tasks: $tasks, onComplete: { _ in }, onEdit: { _ in })
}
