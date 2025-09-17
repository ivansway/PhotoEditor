//
//  RegistrationView.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 11.09.2025.
//

import SwiftUI

struct RegistrationView: View {
    @ObservedObject var viewModel: AuthViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            AuthGeneralView(viewModel: viewModel)
        }
        .onAppear {
            viewModel.authViewState = .registrationView
            viewModel.returnToDefaultState()
        }
        .onDisappear {
            viewModel.authViewState = .loginView
        }
    }
}

