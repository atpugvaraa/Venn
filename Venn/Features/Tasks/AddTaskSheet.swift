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
    
    var body: some View {
        VStack(spacing: 10) {
            TextField("Add Task", text: $taskContent, prompt: Text("Write your Task"))
                .textFieldStyle(.plain)
                .font(.title3)
                .fontWeight(.semibold)
                .frame(height: 28)
                .frame(maxWidth: .infinity)
                .padding()
                .background {
                    RoundedRectangle(cornerRadius: 50)
                        .fill(.background)
                }
                .contentShape(.rect)
            
            if !taskContent.isEmpty {
                Group {
                    switch taskType {
                    case .earnsMoney:
                        Text("Would you earn money from this task?")
                    case .passion:
                        Text("Are you passionate about this?")
                    case .resources:
                        Text("Do you have the resources for this Task?")
                    case .helpful:
                        Text("Does this task help you or others?")
                    }
                }
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .padding(.top)
                .frame(height: 80)
                
                HStack {
                    Button("No") {
                        answer(false)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.blue)
                            .frame(width: 70, height: 36)
                    )
                    .font(.title3)
                    .fontWeight(.semibold)
                    .contentShape(.rect)
                    
                    Spacer()
                    
                    Button("Yes") {
                        answer(true)
                    }
                    .font(.title3)
                    .fontWeight(.semibold)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.blue)
                            .frame(width: 70, height: 36)
                    )
                    .contentShape(.rect)
                }
                .frame(width: 130)
                .buttonStyle(.plain)
                .padding(.top)
                
                Spacer()
                
                Text("\(taskType.rawValue + 1)/\(TaskType.allCases.count)")
                    .frame(maxWidth: .infinity, alignment: .bottomTrailing)
                    .foregroundStyle(.tertiary)
                    .fontWeight(.semibold)
                    .font(.caption)
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding()
    }
    
    func answer(_ value: Bool) {
        answers[taskType] = value

        if let next = TaskType(rawValue: taskType.rawValue + 1) {
            taskType = next
        } else {
            let task = TaskItem(
                id: UUID().hashValue,
                task: taskContent,
                answers: answers
            )

            onComplete(task)
            showAddTaskSheet = false
        }
    }
}
