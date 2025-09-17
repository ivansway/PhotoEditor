//
//  ReusableEmailTextField.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import SwiftUI

struct ReusableEmailTextField: View {
    let placeholder: String
    @Binding var text: String
    var placeholderColor: Color = .init(hex: "#929292")
    var isValid: Bool = true
    var cornerRadius: CGFloat = 8
    
    @FocusState private var isFocused: Bool
    @State private var wasEdited: Bool = false
    
    var body: some View {
        ZStack(alignment: .leading) {
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(placeholderColor)
                    .font(.footnote)
                    .padding(.leading, 16)
            }
            
            TextField("", text: $text)
                .padding(.vertical, 12)
                .padding(.leading, 16)
                .foregroundColor(.black)
                .font(.system(size: 16))
                .focused($isFocused)
                .onChange(of: text) { _, newValue in
                    if !newValue.isEmpty {
                        wasEdited = true
                    }
                }
        }
        .frame(height: 38)
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(wasEdited && !isValid ? .red : .black.opacity(0.3), lineWidth: 1)
        )
    }
}
