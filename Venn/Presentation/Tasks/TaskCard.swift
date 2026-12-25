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
        HStack(spacing: 16) {
            BeadView(regionMask: task.regionMask, size: 18)
                .accessibilityHidden(true)

            Button(action: onEdit) {
                VStack(alignment: .leading) {
                    Text(task.task)
                        .fontWeight(.medium)
                    Text(task.summary)
                        .font(.caption)
                        .opacity(0.7)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .accessibilityHint("Edits this task")

            Button(action: onComplete) {
                Image(systemName: "circle")
                    .font(.title2.weight(.light))
                    .opacity(0.5)
                    .frame(width: 44, height: 44)
                    .contentShape(.rect)
            }
            .accessibilityLabel("Complete \(task.task)")
        }
        .foregroundStyle(Color.ink)
        .buttonStyle(.plain)
    }
}
