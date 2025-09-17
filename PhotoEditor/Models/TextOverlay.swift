//
//  TextOverlay.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import SwiftUI
import Foundation

struct TextOverlayModel: Identifiable, Hashable {
    let id = UUID()
    var text: String = "Новый текст"
    var fontName: String = "Helvetica"
    var fontSize: CGFloat = 32
    var color: Color = .white
    /// Позиция в координатах изображения (точки, origin в левом верхнем углу)
    var position: CGPoint = .zero
    var rotation: Angle = .zero
    var scale: CGFloat = 1.0
}
