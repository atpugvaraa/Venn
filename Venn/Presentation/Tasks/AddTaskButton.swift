//
//  AddTaskButton.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import SwiftUI

/// One view for both states, so it can morph: a "Swipe up" prompt, then an Add Task capsule.
struct AddTaskButton: View {
    var isExpanded: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                VStack(spacing: 4) {
                    Image(systemName: "chevron.up")
                        .font(.title2.weight(.semibold))
                    Text("Swipe up")
                        .font(.footnote.weight(.semibold))
                }
                .foregroundStyle(Color.ink.opacity(0.85))
                .opacity(isExpanded ? 0 : 1)
                .scaleEffect(isExpanded ? 0.6 : 1)
                
                Text("Add Task")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.petalInk)
                    .opacity(isExpanded ? 1 : 0)
                    .scaleEffect(isExpanded ? 1 : 0.6)
            }
            .frame(maxWidth: isExpanded ? .infinity : 120, minHeight: 56)
            .contentShape(Capsule())
            .glassControl(.petal, in: Capsule(), isVisible: isExpanded)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isExpanded ? "Add Task" : "Show Add Task")
    }
}

#Preview {
    @Previewable @State var isExpanded = false
    
    AddTaskButton(isExpanded: isExpanded) {
        withAnimation(.smooth) { isExpanded.toggle() }
    }
    .padding()
}
