//
//  TaskItem.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import Foundation

struct TaskItem: Hashable {
    var id: Int
    var task: String
    var answers: [TaskType: Bool]
}

extension TaskItem {
    var regionMask: Int {
        answers.reduce(0) { mask, answer in
            guard answer.value else { return mask }
            
            return mask | (1 << answer.key.rawValue)
        }
    }
}
