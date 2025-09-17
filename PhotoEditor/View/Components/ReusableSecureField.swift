//
//  ReusableSecureField.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import SwiftUI

struct ReusableSecureField: View {
    let placeholder: String
    @Binding var text: String
    var placeholderColor: Color = .init(hex: "#929292")
    var borderColor: Color = .black.opacity(0.3)
    var cornerRadius: CGFloat = 8
    
    var body: some View {
        ZStack(alignment: .leading) {
            // Плейсхолдер
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(placeholderColor)
                    .font(.footnote)
                    .padding(.leading, 16)
            }
            
            SecureField("", text: $text)
                .padding(.vertical, 12)
                .padding(.leading, 16)
                .foregroundColor(.black)
                .font(.system(size: 16))
        }
        .frame(height: 38)
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(borderColor, lineWidth: 1)
        )
    }
}
