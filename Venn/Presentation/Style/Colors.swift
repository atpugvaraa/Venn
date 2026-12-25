//
//  Colors.swift
//  Venn
//

import SwiftUI

/// Taken from the app icon: its blue water by day, the same water after dark.
extension Color {
    static let water = Color(day: 0xB6DCFE, night: 0x15496F)
    static let waterStrand = Color(day: 0x74B9FB, night: 0x07233C)
    /// The dark side of a glass edge, and shadows on the water.
    static let waterEdge = Color(day: 0x3D8BD0, night: 0x04182A)
    static let ring = Color(day: 0x2F7FC8, night: 0xBFE2FF)
    /// Behind the list.
    static let ground = Color(day: 0xF4FAFF, night: 0x07182A)
    static let ink = Color(day: 0x12304A, night: 0xEAF5FF)

    static let petal = Color(hex: 0xF4B6CC)
    static let petalLine = Color(hex: 0xDB7FA3)
    /// Text on `petal`.
    static let petalInk = Color(hex: 0x4A1029)

    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }

    init(day: UInt32, night: UInt32) {
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: night) : UIColor(hex: day) })
    }
}

private extension UIColor {
    nonisolated convenience init(hex: UInt32) {
        self.init(red: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: 1)
    }
}
