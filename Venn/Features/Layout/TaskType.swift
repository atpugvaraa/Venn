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

    var title: String {
        switch self {
        case .earnsMoney: "Money"
        case .passion: "Passion"
        case .resources: "Resources"
        case .helpful: "Helpful"
        }
    }

    var question: String {
        switch self {
        case .earnsMoney: "Would you earn money from this task?"
        case .passion: "Are you passionate about this?"
        case .resources: "Do you have the resources for this task?"
        case .helpful: "Does this task help you or others?"
        }
    }
}
