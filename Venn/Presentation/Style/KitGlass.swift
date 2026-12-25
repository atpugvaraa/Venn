//
//  KitGlass.swift
//  Venn
//

import LiquidGlassKit
import MetalKit
import SwiftUI

/// Liquid Glass for iOS 17 and 18, as a capsule (or a circle, when the view is square).
struct KitGlass: UIViewRepresentable {
    func makeUIView(context: Context) -> Host { Host() }
    func updateUIView(_ host: Host, context: Context) {}

    final class Host: UIView {
        private let glass = LiquidGlassEffectView(effect: LiquidGlassEffect(style: .clear, isNative: false))

        init() {
            super.init(frame: .zero)
            isUserInteractionEnabled = false
            addSubview(glass)
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

        override func layoutSubviews() {
            super.layoutSubviews()
            // Radius first: the glass copies it while it lays out.
            glass.layer.cornerRadius = min(bounds.width, bounds.height) / 2
            glass.layer.cornerCurve = .continuous
            glass.frame = bounds
            // Every redraw copies what's behind the glass on the main thread, so match the water's rate, not the display's.
            for case let metalView as MTKView in glass.subviews {
                metalView.preferredFramesPerSecond = 30
            }
        }
    }
}
