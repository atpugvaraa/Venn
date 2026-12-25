//
//  TaskRepository.swift
//  Venn
//

/// Where tasks are kept. The domain only knows this protocol; `Data` decides how.
protocol TaskRepository {
    /// False until something has been saved, which is how a first launch is recognised.
    var hasSavedTasks: Bool { get }
    func load() -> [TaskItem]
    func save(_ tasks: [TaskItem])
}
