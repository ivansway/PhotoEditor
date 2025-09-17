//
//  RestorePasswordView.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 15.09.2025.
//

import SwiftUI

struct RestorePasswordView: View {
    @ObservedObject var viewModel: AuthViewModel
    var body: some View {
        
        VStack(alignment: .leading, spacing: 16) {
            
            Spacer()
            
            Text("Восстановить пароль")
           
            ReusableEmailTextField(
                placeholder: viewModel.emailPlaceholderText,
                text: $viewModel.emailText,
                isValid: viewModel.isEmailValid
            )
            
            Button {
                viewModel.resetPasswordWithFirebase()
            } label: {
                Text(viewModel.thirdButtonText)
            }
            .disabled(viewModel.emailText.isEmpty)
            
            
            Spacer()
        }
        .padding(.horizontal)
        .onAppear {
            viewModel.returnToDefaultState()
        }
    }
}
