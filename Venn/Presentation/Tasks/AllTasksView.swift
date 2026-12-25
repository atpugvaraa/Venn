//
//  AllTasksView.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import SwiftUI

struct AllTasksView: View {
    let tasks: [TaskItem]
    let onComplete: (TaskItem) -> Void
    let onEdit: (TaskItem) -> Void
    let onDelete: (TaskItem) -> Void

    var body: some View {
        if tasks.isEmpty {
            ContentUnavailableView("No tasks yet", systemImage: "circle.dashed")
        } else {
            List {
                ForEach(tasks) { task in
                    TaskCard(task: task, onComplete: { onComplete(task) }, onEdit: { onEdit(task) })
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .swipeActions {
                            Button("Delete", role: .destructive) { onDelete(task) }
                            Button("Edit") { onEdit(task) }
                        }
                        .contextMenu {
                            Button("Edit", systemImage: "pencil") { onEdit(task) }
                            Button("Delete", systemImage: "trash", role: .destructive) { onDelete(task) }
                        }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }
}

#Preview {
    AllTasksView(
        tasks: [
            .init(task: "Make the add task sheet", answers: [.passion: true]),
            .init(task: "Make the task item card", answers: [:]),
        ],
        onComplete: { _ in }, onEdit: { _ in }, onDelete: { _ in }
    )
}
