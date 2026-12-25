//
//  AddTaskSheet.swift
//  Venn
//
//  Created by Aarav Gupta on 04/09/26.
//

import SwiftUI

struct AddTaskSheet: View {
    /// Holds the questions back until the keyboard is away, for screens that need the room.
    var asksAfterTyping = false
    /// Called as the answers come in, so a screen can preview where the task is heading.
    var onDraft: (TaskItem) -> Void = { _ in }
    let onComplete: (TaskItem) -> Void
    
    @State private var draft = TaskItem(task: "", answers: [:])
    @State private var taskType: TaskType = .earnsMoney
    @FocusState private var titleFocused: Bool
    
    private var hasTitle: Bool {
        !draft.task.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        VStack(spacing: 10) {
            TextField("Add Task", text: $draft.task, prompt: Text("Write your Task"))
                .textFieldStyle(.plain)
                .font(.title3)
                .fontWeight(.semibold)
                .focused($titleFocused)
                .submitLabel(.done)
                .frame(minHeight: 28)
                .frame(maxWidth: .infinity)
                .padding()
                .background {
                    RoundedRectangle(cornerRadius: 50)
                        .fill(.background)
                }
                .contentShape(.rect)
            
            if hasTitle && !(asksAfterTyping && titleFocused) {
                Text(taskType.question)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .padding(.top)
                    .frame(minHeight: 80)
                
                HStack {
                    pill("No") {
                        answer(false)
                    }
                    
                    Spacer()
                    
                    pill("Yes") {
                        answer(true)
                    }
                }
                .frame(width: 160)
                .padding(.top)
                
                Spacer(minLength: 0)
                
                Text("\(taskType.rawValue + 1)/\(TaskType.allCases.count)")
                    .frame(maxWidth: .infinity, alignment: .bottomTrailing)
                    .foregroundStyle(.tertiary)
                    .fontWeight(.semibold)
                    .font(.caption)
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
        .onAppear { titleFocused = true }
    }
    
    private func pill(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.title3)
                .fontWeight(.semibold)
                .frame(minWidth: 70, minHeight: 36)
                .foregroundStyle(Color.petalInk)
                .background(Color.petal, in: Capsule())
                .padding(.vertical, 4)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
    
    private func answer(_ value: Bool) {
        titleFocused = false
        draft.answers[taskType] = value
        onDraft(draft)

        if let next = TaskType(rawValue: taskType.rawValue + 1) {
            taskType = next
        } else {
            onComplete(draft)
        }
    }
}
