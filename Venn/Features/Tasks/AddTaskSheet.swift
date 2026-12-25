//
//  AddTaskSheet.swift
//  Venn
//
//  Created by Aarav Gupta on 04/09/26.
//

import SwiftUI

struct AddTaskSheet: View {
    @Binding var showAddTaskSheet: Bool
    let onComplete: (TaskItem) -> Void
    
    @State private var taskContent = ""
    @State private var taskType: TaskType = .earnsMoney
    @State private var answers: [TaskType: Bool] = [:]
    @FocusState private var titleFocused: Bool
    
    private var title: String {
        taskContent.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                TextField("Add Task", text: $taskContent, prompt: Text("Write your task"))
                    .textFieldStyle(.plain)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .focused($titleFocused)
                    .submitLabel(.done)
                    .padding()
                    .background {
                        Capsule()
                            .fill(.background)
                    }
                
                if !title.isEmpty {
                    Text(taskType.question)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top)
                    
                    HStack(spacing: 32) {
                        Button("No") {
                            answer(false)
                        }
                        
                        Button("Yes") {
                            answer(true)
                        }
                    }
                    .font(.title3)
                    .fontWeight(.semibold)
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)
                    .padding(.top)
                    
                    Text("\(taskType.rawValue + 1)/\(TaskType.allCases.count)")
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .foregroundStyle(.secondary)
                        .fontWeight(.semibold)
                        .font(.caption)
                }
            }
            .padding()
        }
        .scrollBounceBehavior(.basedOnSize)
        .onAppear { titleFocused = true }
    }
    
    func answer(_ value: Bool) {
        titleFocused = false
        answers[taskType] = value

        if let next = TaskType(rawValue: taskType.rawValue + 1) {
            taskType = next
        } else {
            let task = TaskItem(
                task: title,
                answers: answers
            )

            onComplete(task)
            showAddTaskSheet = false
        }
    }
}
