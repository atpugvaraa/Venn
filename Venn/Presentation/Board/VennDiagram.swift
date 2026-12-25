//
//  VennDiagram.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import SwiftUI

struct VennDiagram: View {
    var tasks: [TaskItem] = []
    var showsLabels = false
    var onTaskTap: (TaskItem) -> Void = { _ in }

    var body: some View {
        GeometryReader { geo in
            let onScreen = { (point: CGPoint) in
                CGPoint(x: geo.size.width / 2 + point.x, y: geo.size.height / 2 + point.y)
            }

            ZStack {
                ForEach(VennGeometry.centers, id: \.type) { circle in
                    Circle()
                        .stroke(lineWidth: 3)
                        .frame(width: VennGeometry.radius * 2, height: VennGeometry.radius * 2)
                        .position(onScreen(circle.center))
                        .accessibilityHidden(true)

                    if showsLabels {
                        Text(circle.type.title)
                            .font(.system(size: 17, weight: .bold))
                            .position(onScreen(labelPosition(for: circle.type)))
                    }
                }

                ForEach(placedTasks, id: \.task.id) { placed in
                    Button {
                        onTaskTap(placed.task)
                    } label: {
                        dot(hasRegion: VennGeometry.hasRegion(placed.task.regionMask))
                            .frame(width: 24, height: 24)
                            .frame(width: 32, height: 32)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(placed.task.task). \(placed.task.summary)")
                    .accessibilityHint("Asks whether this task is completed")
                    .position(onScreen(placed.point))
                }
            }
        }
    }

    /// A ring marks the two combinations that four circles can't draw.
    @ViewBuilder
    private func dot(hasRegion: Bool) -> some View {
        if hasRegion {
            Circle()
        } else {
            Circle()
                .strokeBorder(lineWidth: 5)
        }
    }

    private func labelPosition(for type: TaskType) -> CGPoint {
        switch type {
        case .earnsMoney: CGPoint(x: 0, y: 194)
        case .passion: CGPoint(x: 140, y: -102)
        case .resources: CGPoint(x: 0, y: -196)
        case .helpful: CGPoint(x: -140, y: -102)
        }
    }

    /// Tasks with the same answers take that combination's slots in order.
    private var placedTasks: [(task: TaskItem, point: CGPoint)] {
        var used: [Int: Int] = [:]

        return tasks.map { task in
            let index = used[task.regionMask, default: 0]
            used[task.regionMask] = index + 1
            return (task, VennGeometry.slot(mask: task.regionMask, index: index))
        }
    }
}

#Preview {
    VennDiagram(tasks: (0..<16).map { mask in
        TaskItem(task: "Task \(mask)", answers: Dictionary(uniqueKeysWithValues: TaskType.allCases.map {
            ($0, mask & (1 << $0.rawValue) != 0)
        }))
    }, showsLabels: true)
    .background(.blue.opacity(0.5))
    .preferredColorScheme(.dark)
}
