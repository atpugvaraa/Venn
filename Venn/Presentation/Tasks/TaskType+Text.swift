//
//  TaskType+Text.swift
//  Venn
//

extension TaskType {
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

extension TaskItem {
    /// The "yes" answers in words, e.g. "Money, Helpful".
    var summary: String {
        let yes = TaskType.allCases.filter { answers[$0] == true }
        return yes.isEmpty ? "None of the four" : yes.map(\.title).joined(separator: ", ")
    }
}
