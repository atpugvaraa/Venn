//
//  VennDiagram.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import SwiftUI

struct VennDiagram: View {
    var viewWidth: CGFloat
    var viewHeight: CGFloat
    var tasks: [TaskItem]
    let onTaskTap: (TaskItem) -> Void
    
    var radius: CGFloat
    var layout: [SetRegion]
    
    init(viewWidth: CGFloat, viewHeight: CGFloat, tasks: [TaskItem] = [], radius: CGFloat = 210, onTaskTap: @escaping (TaskItem) -> ()) {
        self.viewWidth = viewWidth
        self.viewHeight = viewHeight
        self.tasks = tasks
        self.onTaskTap = onTaskTap
        
        self.radius = radius
        self.layout = [
            .init(center: .init(x: 75, y: 0), radius: radius),
            .init(center: .init(x: -75, y: 0), radius: radius),
            .init(center: .init(x: 0, y: 75), radius: radius),
            .init(center: .init(x: 0, y: -75), radius: radius)
        ]
    }
    
    var body: some View {
        ZStack {
            ForEach(layout, id: \.self) {
                draw(set: $0)
            }
            
            ForEach(tasks, id: \.id) { task in
                Circle()
                    .frame(width: 24, height: 24)
                    .position(x: viewWidth / 2 + position(for: task).x, y: viewHeight / 2 + position(for: task).y)
                    .onTapGesture {
                        onTaskTap(task)
                    }
            }
        }
    }
    
    func draw(set: SetRegion) -> some View {
        Circle()
            .stroke(lineWidth: 3)
            .frame(width: set.radius, height: set.radius)
            .position(x: set.center.x + viewWidth / 2, y: set.center.y + viewHeight / 2)
    }
    
    func position(for task: TaskItem) -> CGPoint {
        switch task.regionMask {
        case 1:  // Money
            return CGPoint(x: 0, y: 110)

        case 2:  // Passion
            return CGPoint(x: 110, y: 0)

        case 4:  // Resources
            return CGPoint(x: 0, y: -110)

        case 8:  // Helpful
            return CGPoint(x: -110, y: 0)

        case 3:  // Money + Passion
            return CGPoint(x: 70, y: 70)

        case 5:  // Money + Resources
            return CGPoint(x: 0, y: 55)

        case 9:  // Money + Helpful
            return CGPoint(x: -70, y: 70)

        case 6:  // Passion + Resources
            return CGPoint(x: 70, y: -70)

        case 10: // Passion + Helpful
            return CGPoint(x: 55, y: 0)

        case 12: // Resources + Helpful
            return CGPoint(x: -70, y: -70)

        case 7, 11, 13, 14: // three-way
            return CGPoint(x: 0, y: 0)

        case 15: // all four
            return CGPoint(x: 0, y: 0)

        default:
            return CGPoint(x: 0, y: 0)
        }
    }
}

#Preview {
    GeometryReader { geo in
        let size = geo.size
        
        VennDiagram(viewWidth: size.width, viewHeight: size.height) { task in
            
        }
    }
    .ignoresSafeArea()
}
