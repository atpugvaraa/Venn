//
//  ViewStyles.swift
//  Venn
//

import SwiftUI

extension View {
    /// The background of a control: tinted Liquid Glass, from the system on iOS 26 and from LiquidGlassKit before it.
    /// LiquidGlassKit only does capsules and circles here.
    @ViewBuilder
    func glassControl(_ tint: Color, in shape: some InsettableShape, isVisible: Bool = true) -> some View {
        if #available(iOS 26.0, *) {
            glassEffect(isVisible ? .regular.tint(tint).interactive() : .identity, in: shape)
        } else {
            background {
                KitGlass()
                    // Nearly solid, as iOS 26 tints it: any thinner and dark water turns the pink grey.
                    .overlay { shape.fill(tint.opacity(0.92)) }
                    .overlay {
                        shape.strokeBorder(LinearGradient(colors: [.white.opacity(0.7), .white.opacity(0.1), .white.opacity(0.45)],
                                                          startPoint: .top, endPoint: .bottom), lineWidth: 1)
                    }
                    .opacity(isVisible ? 1 : 0)
            }
        }
    }

    /// Drifts and turns very slightly, like something floating. Still when Reduce Motion is on.
    func floating() -> some View {
        modifier(Floating())
    }
}

private struct Floating: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let reach = reduceMotion ? 0.0 : 1.0

        content.keyframeAnimator(initialValue: 0.0, repeating: true) { view, turn in
            view
                .rotationEffect(.degrees(1.3 * sin(turn) * reach))
                .offset(x: 1.5 * cos(turn) * reach, y: 2 * sin(2 * turn) * reach)
        } keyframes: { _ in
            LinearKeyframe(2 * .pi, duration: 10)
        }
    }
}
