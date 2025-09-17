//
//  BannerView.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 16.09.2025.
//

import SwiftUI

struct BannerView: View {
    let text: String
    let backgroundColor: Color
    let onDismiss: () -> Void

    var body: some View {
        HStack {
            Text(text)
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)
                .lineLimit(nil)
            Spacer()
            .padding(.leading, 8)
        }
        .padding()
        .background(backgroundColor)
        .cornerRadius(6)
    }
}
 
struct BannerModifier: ViewModifier {
    @Binding var message: String?
    let backgroundColor: Color
    let autoHideAfter: TimeInterval
    let bottomPadding: CGFloat

    @State private var isVisible = false
    @State private var dismissTimer: Timer?

    func body(content: Content) -> some View {
        content
            .overlay(
                Group {
                    if let text = message, isVisible {
                        BannerView(
                            text: text,
                            backgroundColor: backgroundColor,
                            onDismiss: dismiss
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, bottomPadding)
                        .padding(.horizontal)
                        .transition(.move(edge: .bottom)
                                     .combined(with: .opacity))
                    }
                },
                alignment: .bottom                            
            )
            .onChange(of: message) { new in
                guard new != nil else { return }
                showBanner()
            }
    }

    private func showBanner() {
        dismissTimer?.invalidate()
        withAnimation(.spring()) { isVisible = true }
        dismissTimer = Timer.scheduledTimer(withTimeInterval: autoHideAfter, repeats: false) { _ in
            dismiss()
        }
    }

    private func dismiss() {
        dismissTimer?.invalidate()
        withAnimation(.spring()) { isVisible = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            message = nil
        }
    }
}

extension View {
    func banner(
        message: Binding<String?>,
        backgroundColor: Color = .red,
        autoHideAfter: TimeInterval = 5,
        bottomPadding: CGFloat = 0
    ) -> some View {
        self.modifier(BannerModifier(
            message: message,
            backgroundColor: backgroundColor,
            autoHideAfter: autoHideAfter,
            bottomPadding: bottomPadding
        ))
    }
}
