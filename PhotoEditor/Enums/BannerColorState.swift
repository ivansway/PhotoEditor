//
//  BannerColorState.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import SwiftUI

enum BannerColorState {
    case blue
    case yellow
    case red
    var value: Color {
        switch self {
        case .blue:
            return .blue
        case .yellow:
            return .yellow
        case .red:
            return .red
        }
    }
}
