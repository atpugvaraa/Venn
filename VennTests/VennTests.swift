import Foundation
import Testing
@testable import Venn

struct VennGeometryTests {
    @Test("Every slot sits in its own region", arguments: 0..<16)
    func slotsAreInsideTheirRegion(mask: Int) {
        for index in 0..<12 {
            #expect(VennGeometry.mask(at: VennGeometry.slot(mask: mask, index: index)) == mask)
        }
    }

    @Test("Tasks sharing a region don't stack", arguments: 0..<16)
    func firstSlotsAreDistinct(mask: Int) {
        let slots = (0..<3).map { VennGeometry.slot(mask: mask, index: $0) }
        #expect(Set(slots.map { "\($0.x),\($0.y)" }).count == 3)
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
