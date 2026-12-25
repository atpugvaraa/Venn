//
//  LotusView.swift
//  Venn
//

import SwiftUI

/// The icon's lotus is the diagram itself: the petals are where neighbouring circles overlap,
/// and the hole is where all four do.
struct LotusShape: Shape {
    func path(in rect: CGRect) -> Path {
        Self.centered.offsetBy(dx: rect.midX, dy: rect.midY)
    }

    /// Drawn arc by arc: iOS 18 loses petals when the same shape is built with `intersection` and `union`.
    private static let centered: Path = {
        let centers = VennGeometry.centers.map(\.center)
        let count = centers.count
        let distance = hypot(centers[0].x, centers[0].y)
        // Where neighbouring circles cross: far out at a petal's tip, and close in at a corner of the hole.
        let half = distance / 2.squareRoot()
        let reach = (VennGeometry.radius * VennGeometry.radius - half * half).squareRoot()
        // Where opposite circles cross: the notch between two petals.
        let notch = (VennGeometry.radius * VennGeometry.radius - distance * distance).squareRoot()

        func onAxis(_ index: Int) -> CGPoint {
            let center = centers[index % count]
            return CGPoint(x: center.x / distance * notch, y: center.y / distance * notch)
        }
        func onDiagonal(_ index: Int, _ length: CGFloat) -> CGPoint {
            let a = centers[index % count], b = centers[(index + 1) % count]
            let scale = length / hypot(a.x + b.x, a.y + b.y)
            return CGPoint(x: (a.x + b.x) * scale, y: (a.y + b.y) * scale)
        }

        var path = Path()
        // Each petal runs from notch to tip along the next circle, then back to a notch along its own.
        path.move(to: onAxis(0))
        for index in 0..<count {
            path.addArc(around: centers[(index + 1) % count], to: onDiagonal(index, reach + half))
            path.addArc(around: centers[index], to: onAxis(index + 1))
        }
        path.closeSubpath()
        // The hole goes round the other way, so it stays empty. Each side belongs to the circle opposite.
        path.move(to: onDiagonal(count - 1, reach - half))
        for index in (0..<count).reversed() {
            path.addArc(around: centers[(index + 2) % count], to: onDiagonal(index + count - 1, reach - half))
        }
        path.closeSubpath()
        return path
    }()
}

private extension Path {
    /// Continues along a circle to `end`, the short way round.
    mutating func addArc(around center: CGPoint, to end: CGPoint) {
        guard let start = currentPoint else { return }
        let from = atan2(start.y - center.y, start.x - center.x)
        let to = atan2(end.y - center.y, end.x - center.x)
        addRelativeArc(center: center, radius: VennGeometry.radius, startAngle: .radians(from),
                       delta: .radians(remainder(to - from, 2 * .pi)))
    }
}

struct LotusView: View {
    @Environment(\.colorScheme) private var colorScheme

    private let lotus = LotusShape()

    var body: some View {
        ZStack {
            // The glass edge: dark where the outline runs down, white where it runs across.
            // Cut away under the petals, so only water shows through them.
            ZStack {
                ForEach([-1.5, 1.5], id: \.self) { lotus.fill(Color.waterEdge).offset(x: $0) }
                ForEach([-1.2, 1.2], id: \.self) { lotus.fill(.white).offset(y: $0) }
                lotus.blendMode(.destinationOut)
            }
            .compositingGroup()

            lotus
                .fill(RadialGradient(colors: [.white, .petal], center: .center, startRadius: 41, endRadius: 106))
                // Lower petals let more water through; dark water muddies them sooner.
                .mask {
                    LinearGradient(colors: [.black, .black.opacity(colorScheme == .dark ? 0.92 : 0.8)],
                                   startPoint: UnitPoint(x: 0.5, y: 0.2), endPoint: .bottom)
                }
            lotus.fill(RadialGradient(colors: [.white.opacity(0.9), .white.opacity(0)], center: .center, startRadius: 27, endRadius: 58))
            lotus.fill(LinearGradient(colors: [.clear, Color(hex: 0x8E8FD0).opacity(0.16)], startPoint: .center, endPoint: .bottom))
            lotus.stroke(.white.opacity(0.42), lineWidth: 6).clipShape(lotus)
        }
        .frame(width: 240, height: 240)
        .compositingGroup()
        .shadow(color: .waterEdge.opacity(0.28), radius: 6, y: 4)
    }
}

/// The four circles: dashed, with a solid line drawn round each one whose answer is yes.
struct RingsView: View {
    /// Yes answers, as the same bits as `TaskItem.regionMask`.
    var yesMask: Int

    var body: some View {
        // The petals' own edge stands in where a circle runs along it.
        ZStack {
            circles(.ring.opacity(0.75))
                .mask {
                    ZStack {
                        Rectangle()
                        LotusShape().blendMode(.destinationOut)
                        LotusShape().stroke(lineWidth: 5).blendMode(.destinationOut)
                    }
                    .compositingGroup()
                }
            circles(.petalLine.opacity(0.65))
                .mask {
                    ZStack {
                        LotusShape()
                        LotusShape().stroke(lineWidth: 9).blendMode(.destinationOut)
                    }
                    .compositingGroup()
                }
        }
        .frame(width: 366, height: 366)
        .animation(.smooth(duration: 0.6), value: yesMask)
    }

    private func circles(_ color: Color) -> some View {
        // 66 dashes to a circle.
        let step = 2 * .pi * VennGeometry.radius / 66

        return ZStack {
            ForEach(VennGeometry.centers, id: \.type) { circle in
                let isYes = yesMask & (1 << circle.type.rawValue) != 0

                ZStack {
                    Circle().stroke(color, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, dash: [step * 0.42, step * 0.58]))
                    Circle().trim(from: 0, to: isYes ? 1 : 0)
                        .stroke(color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .opacity(isYes ? 1 : 0)
                }
                .frame(width: VennGeometry.radius * 2, height: VennGeometry.radius * 2)
                .offset(x: circle.center.x, y: circle.center.y)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// A task, as the icon draws it. A ring marks the two combinations that four circles can't draw.
struct BeadView: View {
    var regionMask: Int
    var size: CGFloat = 24

    var body: some View {
        ZStack {
            if VennGeometry.hasRegion(regionMask) {
                // Lines the bead up against the water; on a petal it would only look dirty.
                Circle().fill(Color.waterEdge.opacity(isOnPetal ? 0 : 0.9)).padding(-size * 0.045)
                Circle().fill(color)
                Circle().strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.5), .white.opacity(0.05), .white.opacity(0.4)], startPoint: .top, endPoint: .bottom),
                    lineWidth: size * 0.045)
            } else {
                Circle().strokeBorder(color, lineWidth: size * 0.21)
            }
        }
        .frame(width: size, height: size)
        .shadow(color: .waterEdge.opacity(0.35), radius: size * 0.12, y: size * 0.12)
    }

    private var isOnPetal: Bool {
        (2...3).contains(regionMask.nonzeroBitCount)
    }

    private var color: Color {
        switch regionMask.nonzeroBitCount {
        case 0: .white
        case 1: Color(hex: 0x8FD07F)
        case 4: Color(hex: 0xFFE95F)
        default: Color(hex: 0xEC7FA8)
        }
    }
}
