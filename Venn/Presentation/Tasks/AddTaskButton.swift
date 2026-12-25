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
                .opacity(isExpanded ? 0 : 1)
                .scaleEffect(isExpanded ? 0.6 : 1)
                
                Text("Add Task")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .opacity(isExpanded ? 1 : 0)
                    .scaleEffect(isExpanded ? 1 : 0.6)
            }
            .frame(maxWidth: isExpanded ? .infinity : 120, minHeight: 56)
            .contentShape(Capsule())
            .modifier(CapsuleSurface(isVisible: isExpanded))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isExpanded ? "Add Task" : "Show Add Task")
    }
}

/// Liquid Glass on iOS 26, a material before it.
private struct CapsuleSurface: ViewModifier {
    var isVisible: Bool
    
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(isVisible ? .regular.interactive() : .identity, in: .capsule)
        } else {
            content.background(Capsule().fill(.ultraThinMaterial).opacity(isVisible ? 1 : 0))
        }
    }
}

#Preview {
    @Previewable @State var isExpanded = false
    
    AddTaskButton(isExpanded: isExpanded) {
        withAnimation(.smooth) { isExpanded.toggle() }
    }
    .padding()
}
