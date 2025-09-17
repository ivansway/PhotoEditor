//
//  AppProgressView.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import SwiftUI

struct AppProgressView: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .edgesIgnoringSafeArea(.all)
            
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .scaleEffect(1.5)
                .onTapGesture {}
        }
    }
}
