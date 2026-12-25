//
//  TaskType.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

/// The four questions. Raw values are saved to disk and used as bit positions, so don't reorder.
enum TaskType: Int, CaseIterable, Codable, Identifiable {
    case earnsMoney
    case passion
    case resources
    case helpful

    var id: Self { self }
}
