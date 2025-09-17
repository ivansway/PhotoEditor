//
//  Color.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 11.09.2025.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    static func cecece() -> Color {
        return self.init(hex: "#CECECE")
    }
}

// Helper: get current root view controller (used by SaveShareHelper)
extension UIApplication {
    var currentRootViewController: UIViewController? {
        return self.connectedScenes
            .filter { $0.activationState == .foregroundActive }
            .compactMap { $0 as? UIWindowScene }
            .first?.windows
            .filter { $0.isKeyWindow }
            .first?.rootViewController
    }
}

extension UIImage {
    func rotated(by radians: CGFloat) -> UIImage? {
        // compute new size
        let newRect = CGRect(origin: .zero, size: size).applying(CGAffineTransform(rotationAngle: radians))
        let newSize = CGSize(width: abs(newRect.width), height: abs(newRect.height))

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false

        let renderer = UIGraphicsImageRenderer(size: newSize, format: format)
        return renderer.image { ctx in
            ctx.cgContext.translateBy(x: newSize.width / 2.0, y: newSize.height / 2.0)
            ctx.cgContext.rotate(by: radians)
            self.draw(in: CGRect(x: -size.width/2.0, y: -size.height/2.0, width: size.width, height: size.height))
        }
    }

    func resized(to targetSize: CGSize) -> UIImage? {
        guard size != targetSize else { return self }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { ctx in
            self.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
