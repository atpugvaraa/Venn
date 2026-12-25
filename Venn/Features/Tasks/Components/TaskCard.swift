//
//  TaskCard.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import SwiftUI

struct TaskCard: View {
    var task: TaskItem
    let onComplete: () -> Void
    let onEdit: () -> Void

    var body: some View {
        HStack {
            Button(action: onComplete) {
                Image(systemName: "circle")
                    .font(.title3)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Complete \(task.task)")

            Button(action: onEdit) {
                VStack(alignment: .leading) {
                    Text(task.task)
                    Text(task.summary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .accessibilityHint("Edits this task")
        }
        .buttonStyle(.plain)
    }
}
