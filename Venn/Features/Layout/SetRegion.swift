//
//  SetRegion.swift
//  Venn
//
//  Created by Aarav Gupta on 18/07/26.
//

import Foundation

enum TaskType: Int, CaseIterable, Codable {
    case earnsMoney
    case passion
    case resources
    case helpful
}

struct SetRegion: Hashable {
    let center: CGPoint
    let radius: CGFloat
}
