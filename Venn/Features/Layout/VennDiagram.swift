//
//  VennDiagram.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import SwiftUI

struct VennDiagram: View {
    var tasks: [TaskItem] = []
    let onTaskTap: (TaskItem) -> Void

    var body: some View {
        GeometryReader { geo in
            // Fit the drawing (about 1 wide, 0.9 tall) into whatever space there is.
            let unit = min(geo.size.width, geo.size.height / 0.9)

            let onScreen = { (point: CGPoint) in
                CGPoint(x: geo.size.width / 2 + point.x * unit, y: geo.size.height / 2 + point.y * unit)
            }

            ZStack {
                ForEach(VennGeometry.ellipses, id: \.type) { ellipse in
                    Ellipse()
                        .fill(.pink.opacity(0.14))
                        .stroke(.white.opacity(0.85), lineWidth: 2)
                        .frame(width: VennGeometry.Ellipse.semiMajor * 2 * unit, height: VennGeometry.Ellipse.semiMinor * 2 * unit)
                        .rotationEffect(.degrees(ellipse.degrees))
                        .position(onScreen(ellipse.center))
                        .accessibilityHidden(true)

                    Text(ellipse.type.title)
                        .font(.footnote.weight(.bold))
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .fixedSize()
                        .position(onScreen(ellipse.labelPosition))
                        .accessibilityHidden(true)
                }

                ForEach(placedTasks, id: \.task.id) { placed in
                    Button {
                        onTaskTap(placed.task)
                    } label: {
                        Circle()
                            .fill(.yellow)
                            .stroke(.black.opacity(0.4), lineWidth: 1)
                            .frame(width: 18, height: 18)
                            .frame(width: 30, height: 30)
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

    /// Tasks that share a region take that region's slots in order.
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
    }) { _ in }
    .background(.blue.opacity(0.5))
    .preferredColorScheme(.dark)
}
