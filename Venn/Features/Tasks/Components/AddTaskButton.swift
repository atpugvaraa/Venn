//
//  AddTaskButton.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import SwiftUI

struct AddTaskButton: View {
    @Binding var showAddTaskSheet: Bool
    
    var body: some View {
        if #available(iOS 26.0, *) {
            button
                .buttonSizing(.flexible)
                .buttonStyle(.glass)
        } else {
            button
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .tint(.primary)
        }
    }

    private var button: some View {
        Button {
            // open add task sheet
            // have the task sheet have a small example
            showAddTaskSheet.toggle()
        } label: {
            Text("Add Task")
                .font(.title2)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, minHeight: 48)
        }
    }
}

#Preview {
    @Previewable @State var showAddTaskSheet: Bool = false
    
    AddTaskButton(showAddTaskSheet: $showAddTaskSheet)
}
