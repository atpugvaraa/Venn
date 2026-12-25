//
//  TaskItem.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import Foundation

struct TaskItem: Hashable, Codable, Identifiable {
    var id = UUID()
    var task: String
    var answers: [TaskType: Bool]
}

extension TaskItem {
    /// The "yes" answers in words, e.g. "Money, Helpful".
    var summary: String {
        let yes = TaskType.allCases.filter { answers[$0] == true }
        return yes.isEmpty ? "None of the four" : yes.map(\.title).joined(separator: ", ")
    }

    var regionMask: Int {
        answers.reduce(0) { mask, answer in
            guard answer.value else { return mask }
            
            return mask | (1 << answer.key.rawValue)
        }
    }
}

/// Saves the task list as a JSON file on the device.
/// New stored properties must be optional, or older saved files stop loading.
extension [TaskItem] {
    private static var fileURL: URL {
        .applicationSupportDirectory.appending(path: "tasks.json")
    }

    static func load() -> Self {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }

        do {
            return try JSONDecoder().decode(Self.self, from: data)
        } catch {
            assertionFailure("Could not read saved tasks: \(error)")
            return []
        }
    }

    func save() {
        do {
            try FileManager.default.createDirectory(at: .applicationSupportDirectory, withIntermediateDirectories: true)
            try JSONEncoder().encode(self).write(to: Self.fileURL, options: .atomic)
        } catch {
            assertionFailure("Could not save tasks: \(error)")
        }
    }
}
