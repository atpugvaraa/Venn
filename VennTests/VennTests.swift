import Foundation
import SwiftUI
import Testing
@testable import Venn

struct VennGeometryTests {
    static let drawable = (0..<16).filter(VennGeometry.hasRegion)

    @Test("Every slot sits in its own region", arguments: drawable)
    func slotsAreInsideTheirRegion(mask: Int) {
        for index in 0..<7 {
            #expect(VennGeometry.mask(at: VennGeometry.slot(mask: mask, index: index)) == mask)
        }
    }

    @Test("Tasks sharing a combination don't stack", arguments: 0..<16)
    func firstSlotsAreDistinct(mask: Int) {
        let slots = (0..<3).map { VennGeometry.slot(mask: mask, index: $0) }
        #expect(Set(slots.map { "\($0.x),\($0.y)" }).count == 3)
    }
}

struct LotusShapeTests {
    /// The petals are exactly where two or three circles overlap. iOS 18 once drew only half of them.
    @Test @MainActor func petalsAreWhereNeighbouringCirclesOverlap() {
        let lotus = LotusShape().path(in: .zero)
        for x in stride(from: CGFloat(-179), through: 180, by: 6) {
            for y in stride(from: CGFloat(-179), through: 180, by: 6) {
                let point = CGPoint(x: x, y: y)
                let toEdge = VennGeometry.centers.map { abs(hypot(x - $0.center.x, y - $0.center.y) - VennGeometry.radius) }.min()!
                guard toEdge > 0.5 else { continue } // Too close to call: curves are approximated.
                let mask = VennGeometry.mask(at: point)
                #expect(lotus.contains(point) == (2...3).contains(mask.nonzeroBitCount), "\(point)")
            }
        }
    }
}

struct TaskItemTests {
    @Test func regionMaskSetsOneBitPerYes() {
        let task = TaskItem(task: "Ship", answers: [.earnsMoney: true, .passion: false, .helpful: true])
        #expect(task.regionMask == 9)
        #expect(task.summary == "Money, Helpful")
    }

    /// The exact shape written by version 1.0. If this fails, an update would lose people's tasks.
    @Test func readsTasksSavedByVersionOne() throws {
        let json = #"[{"task":"Ship Venn","answers":[3,false,2,false,1,true,0,true],"id":"9F676F20-CE38-4F2F-B570-720E5E4AA992"}]"#
        let tasks = try JSONDecoder().decode([TaskItem].self, from: Data(json.utf8))
        #expect(tasks.first?.regionMask == 3)
    }
}

struct BoardTests {
    private let repository = FileTaskRepository(
        fileURL: .temporaryDirectory.appending(path: "Venn tests \(UUID().uuidString)/tasks.json")
    )

    @Test func changesSurviveAReload() {
        let board = BoardViewModel(repository: repository)
        #expect(board.showOnboarding)

        board.finishOnboarding(adding: TaskItem(task: "  Ship  ", answers: [:]))
        board.add(TaskItem(task: "   ", answers: [:]))
        #expect(board.tasks.map(\.task) == ["Ship"])

        var edited = board.tasks[0]
        edited.task = "Ship Venn"
        board.update(edited)

        let reloaded = BoardViewModel(repository: repository)
        #expect(reloaded.tasks == [edited])
        #expect(!reloaded.showOnboarding)

        reloaded.remove(edited)
        #expect(BoardViewModel(repository: repository).tasks.isEmpty)
    }

    @Test func skippingOnboardingIsRemembered() {
        BoardViewModel(repository: repository).finishOnboarding(adding: nil)
        #expect(!BoardViewModel(repository: repository).showOnboarding)
    }
}
