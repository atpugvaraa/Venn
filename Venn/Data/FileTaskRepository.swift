//
//  FileTaskRepository.swift
//  Venn
//

import Foundation

/// Keeps the task list in a JSON file on the device.
struct FileTaskRepository: TaskRepository {
    var fileURL: URL = .applicationSupportDirectory.appending(path: "tasks.json")

    var hasSavedTasks: Bool {
        FileManager.default.fileExists(atPath: fileURL.path(percentEncoded: false))
    }

    func load() -> [TaskItem] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }

        do {
            return try JSONDecoder().decode([TaskItem].self, from: data)
        } catch {
            assertionFailure("Could not read saved tasks: \(error)")
            return []
        }
    }

    func save(_ tasks: [TaskItem]) {
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(tasks).write(to: fileURL, options: .atomic)
        } catch {
            assertionFailure("Could not save tasks: \(error)")
        }
    }
}
