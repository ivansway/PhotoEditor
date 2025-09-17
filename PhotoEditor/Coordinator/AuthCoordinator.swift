//
//  AuthCoordinator.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 11.09.2025.
//

import Swinject
import SwiftUI

protocol AuthCoordinatorProtocol: ObservableObject {
    func buildLoginView(viewModel: AuthViewModel, onDismiss: (() -> Void)?) -> AnyView
    func buildRegistrationView() -> AnyView
    func buildRestorePasswordView() -> AnyView
}

final class AuthCoordinator: AuthCoordinatorProtocol {
    private let container: Resolver
    init(container: Resolver) { self.container = container }
}

extension AuthCoordinator {
    func buildLoginView(viewModel: AuthViewModel, onDismiss: (() -> Void)? = nil) -> AnyView {
        let view = LoginView(viewModel: viewModel, onDismiss: onDismiss)
        return AnyView(view)
    }

    func buildRegistrationView() -> AnyView {
        let view = container.resolve(RegistrationView.self)
        return AnyView(view)
    }
    
    func buildRestorePasswordView() -> AnyView {
        let view = container.resolve(RestorePasswordView.self)
        return AnyView(view)
    }
}

