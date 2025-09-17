//
//  AuthGeneralView.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import SwiftUI

struct AuthGeneralView: View {
    @ObservedObject var viewModel: AuthViewModel
    var onDismiss: (() -> Void)? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Spacer()
            
            HStack() {
                Spacer()
                Text(viewModel.titleText)
                Spacer()
            }
            
            ReusableEmailTextField(
                placeholder: viewModel.emailPlaceholderText,
                text: $viewModel.emailText,
                isValid: viewModel.isEmailValid
            )
            
            ReusableSecureField(
                placeholder: viewModel.passwordPlaceholderText,
                text: $viewModel.passwordText
            )
            
            Button {
                viewModel.performAuthWithFirebase()
            } label: {
                Text(viewModel.primaryButtonText)
            }
            .disabled(viewModel.emailText.isEmpty || viewModel.passwordText.isEmpty)
            
            
            Button {
                viewModel.loginWithGoogle()
            } label: {
                Text(viewModel.secondaryButtonText)
            }
            
            Button {
                viewModel.navigationPath.append(AuthRoute.restorePassword)

            } label: {
                Text(viewModel.thirdButtonText)
            }
            
            Button {
                viewModel.logoutWithFirebase()
            } label: {
                Text("Log out")
            }
            
            
        }
        .onChange(of: viewModel.isLoggedIn, perform: { isLoggedIn in
            if isLoggedIn {
                onDismiss?()
            }
        })
        .padding(.horizontal)
        .fixedSize(horizontal: false, vertical: true)
    }
}

