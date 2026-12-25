//
//  TaskUseCases.swift
//  Venn
//
//  One type per thing the user can do to the task list. Each returns the new list and saves it.
//

import Foundation

struct AddTask {
    let repository: TaskRepository

    func callAsFunction(_ task: TaskItem, to tasks: [TaskItem]) -> [TaskItem] {
        guard let task = task.withTrimmedTitle else { return tasks }
        let updated = tasks + [task]
        repository.save(updated)
        return updated
    }
}

struct UpdateTask {
    let repository: TaskRepository

    func callAsFunction(_ task: TaskItem, in tasks: [TaskItem]) -> [TaskItem] {
        guard let task = task.withTrimmedTitle else { return tasks }
        let updated = tasks.map { $0.id == task.id ? task : $0 }
        repository.save(updated)
        return updated
    }
}

/// Completing a task and deleting it both remove it.
struct RemoveTask {
    let repository: TaskRepository

    func callAsFunction(_ task: TaskItem, from tasks: [TaskItem]) -> [TaskItem] {
        let updated = tasks.filter { $0.id != task.id }
        repository.save(updated)
        return updated
    }
}

private extension TaskItem {
    /// `nil` when there is nothing but spaces to call the task.
    var withTrimmedTitle: TaskItem? {
        var copy = self
        copy.task = task.trimmingCharacters(in: .whitespacesAndNewlines)
        return copy.task.isEmpty ? nil : copy
    }
}
