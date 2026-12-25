import SwiftUI

@main
struct VennApp: App {
    /// The one place that picks concrete types and wires the layers together.
    @State private var board = BoardViewModel(repository: FileTaskRepository())

    var body: some Scene {
        WindowGroup {
            ContentView(board: board)
                .preferredColorScheme(.dark)
        }
    }
}
