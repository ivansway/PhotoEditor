//
//  ContentView.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 11.09.2025.
//

import SwiftUI

struct LoginView: View {
    @ObservedObject var viewModel: AuthViewModel
    var onDismiss: (() -> Void)? = nil
    
    var body: some View {
        NavigationStack(path: $viewModel.navigationPath) {
            VStack(alignment: .leading, spacing: 16) {
                AuthGeneralView(viewModel: viewModel, onDismiss: onDismiss)
                
                Button {
                    viewModel.navigationPath.append(AuthRoute.registration)
                } label: {
                    Text("Регистрация")
                }
                .padding(.horizontal)

            }
            .navigationDestination(for: AuthRoute.self) { route in
                switch route {
                case .registration:
                    RegistrationView(viewModel: viewModel)
                case .restorePassword:
                    RestorePasswordView(viewModel: viewModel)
                default:
                    EmptyView()
                    
                }
            }
        }
        .banner(
            message: $viewModel.bannerMessage,
            backgroundColor: viewModel.bannerColor.value,
            autoHideAfter: 5,
            bottomPadding: 10
        )
        .overlay {
            if viewModel.isLoading {
                AppProgressView()
            }
        }
        .onAppear {
            viewModel.authViewState = .loginView
        }
    }
}
