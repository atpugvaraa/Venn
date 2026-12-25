//
//  VennGeometry.swift
//  Venn
//

import CoreGraphics

/// The classic four-ellipse Venn diagram: the only simple shape that has a region for
/// every combination of four sets (circles can't show two of them).
///
/// All values are in "diagram units": (0, 0) is the middle, y points down,
/// and one unit is the width the diagram is drawn at.
enum VennGeometry {
    struct Ellipse {
        let type: TaskType
        let center: CGPoint
        /// Clockwise tilt on screen, in degrees.
        let degrees: CGFloat
        let labelPosition: CGPoint

        static let semiMajor: CGFloat = 0.36
        static let semiMinor: CGFloat = 0.225

        /// Negative inside the ellipse, positive outside, roughly the distance to its edge.
        func signedDistance(to point: CGPoint) -> CGFloat {
            let angle = degrees * .pi / 180
            let x = point.x - center.x
            let y = point.y - center.y
            let along = x * cos(angle) + y * sin(angle)
            let across = y * cos(angle) - x * sin(angle)
            return (hypot(along / Self.semiMajor, across / Self.semiMinor) - 1) * Self.semiMinor
        }
    }

    static let ellipses: [Ellipse] = [
        Ellipse(type: .earnsMoney, center: CGPoint(x: -0.147, y: 0.05), degrees: 40, labelPosition: CGPoint(x: -0.40, y: -0.28)),
        Ellipse(type: .passion, center: CGPoint(x: -0.047, y: -0.05), degrees: 40, labelPosition: CGPoint(x: -0.21, y: -0.37)),
        Ellipse(type: .resources, center: CGPoint(x: 0.047, y: -0.05), degrees: -40, labelPosition: CGPoint(x: 0.21, y: -0.37)),
        Ellipse(type: .helpful, center: CGPoint(x: 0.147, y: 0.05), degrees: -40, labelPosition: CGPoint(x: 0.40, y: -0.28))
    ]

    /// Which ellipses contain the point, as the same bits as `TaskItem.regionMask`.
    static func mask(at point: CGPoint) -> Int {
        ellipses.reduce(0) { mask, ellipse in
            ellipse.signedDistance(to: point) < 0 ? mask | (1 << ellipse.type.rawValue) : mask
        }
    }

    /// Where to put the `index`-th task of a region. The first slot is the roomiest spot,
    /// and each later one is as far from the earlier ones as the region allows.
    static func slot(mask: Int, index: Int) -> CGPoint {
        let slots = slotsByMask[mask] ?? []
        return slots.isEmpty ? .zero : slots[index % slots.count]
    }

    private static let slotsByMask: [Int: [CGPoint]] = {
        var samples: [Int: [(point: CGPoint, clearance: CGFloat)]] = [:]

        for column in -46...46 {
            for row in -36...44 {
                let point = CGPoint(x: CGFloat(column) / 100, y: CGFloat(row) / 100)
                let region = mask(at: point)
                if region == 0 { continue }

                let clearance = ellipses.map { abs($0.signedDistance(to: point)) }.min() ?? 0
                samples[region, default: []].append((point, clearance))
            }
        }

        var slots = samples.mapValues { samples in
            var remaining = samples
            var chosen: [CGPoint] = []

            while chosen.count < 12, !remaining.isEmpty {
                func score(_ sample: (point: CGPoint, clearance: CGFloat)) -> CGFloat {
                    let spacing = chosen.map { hypot($0.x - sample.point.x, $0.y - sample.point.y) }.min() ?? 1
                    return min(spacing, sample.clearance * 3)
                }

                let best = remaining.indices.max { score(remaining[$0]) < score(remaining[$1]) }!
                chosen.append(remaining.remove(at: best).point)
            }

            return chosen
        }

        // Tasks with four "no" answers wait in a row below the diagram, filled from the middle.
        slots[0] = [0, -1, 1, -2, 2, -3, 3].map { CGPoint(x: CGFloat($0) * 0.08, y: 0.40) }

        return slots
    }()
}
