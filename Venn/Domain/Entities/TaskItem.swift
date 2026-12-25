//
//  TaskItem.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import Foundation

/// New stored properties must be optional, or tasks saved by an older version stop loading.
struct TaskItem: Hashable, Codable, Identifiable {
    var id = UUID()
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
