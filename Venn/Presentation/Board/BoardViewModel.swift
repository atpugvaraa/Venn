//
//  BoardViewModel.swift
//  Venn
//

import Observation

/// What the screens read and call. It holds the list and hands changes to the use cases.
@Observable
final class BoardViewModel {
    private(set) var tasks: [TaskItem]
    var showOnboarding: Bool

    private let repository: TaskRepository

    init(repository: TaskRepository) {
        self.repository = repository
        tasks = repository.load()
        showOnboarding = !repository.hasSavedTasks
    }

    func add(_ task: TaskItem) {
        tasks = AddTask(repository: repository)(task, to: tasks)
    }

    func update(_ task: TaskItem) {
        tasks = UpdateTask(repository: repository)(task, in: tasks)
    }

    func remove(_ task: TaskItem) {
        tasks = RemoveTask(repository: repository)(task, from: tasks)
    }

    /// Saves even when skipped, so onboarding doesn't come back.
    func finishOnboarding(adding task: TaskItem?) {
        if let task {
            add(task)
        }
        repository.save(tasks)
        showOnboarding = false
    }
}
