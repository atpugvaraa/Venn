//
//  VennGeometry.swift
//  Venn
//

import CoreGraphics

/// Four circles, in points from the middle of the diagram (y points down).
///
/// Circles can make 14 of the 16 answer combinations. The two that pair opposite circles
/// (Money + Resources, Passion + Helpful) have no overlap of their own.
enum VennGeometry {
    static let radius: CGFloat = 105

    static let centers: [(type: TaskType, center: CGPoint)] = [
        (.earnsMoney, CGPoint(x: 0, y: 75)),
        (.passion, CGPoint(x: 75, y: 0)),
        (.resources, CGPoint(x: 0, y: -75)),
        (.helpful, CGPoint(x: -75, y: 0))
    ]

    static func hasRegion(_ mask: Int) -> Bool {
        mask != 5 && mask != 10
    }

    /// Which circles contain the point, as the same bits as `TaskItem.regionMask`.
    static func mask(at point: CGPoint) -> Int {
        centers.reduce(0) { mask, circle in
            hypot(point.x - circle.center.x, point.y - circle.center.y) < radius ? mask | (1 << circle.type.rawValue) : mask
        }
    }

    /// Where to put the `index`-th task that has these answers.
    static func slot(mask: Int, index: Int) -> CGPoint {
        let slots = slotsByMask[mask] ?? []
        return slots.isEmpty ? .zero : slots[index % slots.count]
    }

    /// The hand-picked spot for each combination that has one.
    private static let anchors: [Int: CGPoint] = [
        1: CGPoint(x: 0, y: 110), 2: CGPoint(x: 110, y: 0), 4: CGPoint(x: 0, y: -110), 8: CGPoint(x: -110, y: 0),
        3: CGPoint(x: 70, y: 70), 6: CGPoint(x: 70, y: -70), 9: CGPoint(x: -70, y: 70), 12: CGPoint(x: -70, y: -70),
        5: CGPoint(x: 0, y: 55), 10: CGPoint(x: 55, y: 0), 15: CGPoint(x: 0, y: 0)
    ]

    private static let slotsByMask: [Int: [CGPoint]] = {
        var samples: [Int: [(point: CGPoint, clearance: CGFloat)]] = [:]

        for x in stride(from: CGFloat(-180), through: 180, by: 3) {
            for y in stride(from: CGFloat(-180), through: 180, by: 3) {
                let point = CGPoint(x: x, y: y)
                let clearance = centers.map { abs(hypot(x - $0.center.x, y - $0.center.y) - radius) }.min() ?? 0
                samples[mask(at: point), default: []].append((point, clearance))
            }
        }

        var slots: [Int: [CGPoint]] = [:]

        // Tasks that share a region spread out from the anchor as far as the region allows.
        for (mask, samples) in samples where mask != 0 {
            var remaining = samples
            var chosen = anchors[mask].map { [$0] } ?? []

            while chosen.count < 12, !remaining.isEmpty {
                func score(_ sample: (point: CGPoint, clearance: CGFloat)) -> CGFloat {
                    let spacing = chosen.map { hypot($0.x - sample.point.x, $0.y - sample.point.y) }.min() ?? 1000
                    return min(spacing, sample.clearance * 3)
                }

                let best = remaining.indices.max { score(remaining[$0]) < score(remaining[$1]) }!
                chosen.append(remaining.remove(at: best).point)
            }

            slots[mask] = chosen
        }

        // Four "no" answers: a row below the circles, filled from the middle.
        slots[0] = [0, -1, 1, -2, 2, -3, 3].map { CGPoint(x: CGFloat($0) * 30, y: 222) }

        // No region of their own: cluster around the anchor.
        for mask in [5, 10] {
            let offsets = [(0, 0), (-28, 0), (28, 0), (0, -28), (0, 28), (-28, -28), (28, 28)]
            slots[mask] = offsets.map { CGPoint(x: anchors[mask]!.x + CGFloat($0.0), y: anchors[mask]!.y + CGFloat($0.1)) }
        }

        return slots
    }()
}
