//
//  WaterView.swift
//  Venn
//

import SwiftUI

/// The icon's water, slowly moving. Still when Reduce Motion is on.
struct WaterView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Seconds for the pattern to come back to where it started.
    private let loop = 48.0

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { context in
                let time = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: loop)

                // Measured from the top, so the pattern stays put while the panel changes height.
                Rectangle().colorEffect(ShaderLibrary.waterCaustic(
                    .float2(geo.size.width / 2, 0),
                    .float(geo.size.width * 1.25),
                    .float(reduceMotion ? 0 : time / loop),
                    .color(.water),
                    .color(.waterStrand)
                ))
            }
            .overlay {
                LinearGradient(colors: [.waterStrand.opacity(0), .waterStrand.opacity(0.45)], startPoint: .center, endPoint: .bottom)
            }
        }
        .accessibilityHidden(true)
    }
}
