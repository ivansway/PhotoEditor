//
//  AuthAssembly.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 11.09.2025.
//

import Swinject
import SwiftUI

final class AuthViewAssembly: Assembly {
    func assemble(container: Container) {
        container.register(LoginView.self) { resolver in
            let viewModel = resolver.resolve(AuthViewModel.self)!
            return LoginView(viewModel: viewModel)
        }
        container.register(RegistrationView.self) { resolver in
            let viewModel = resolver.resolve(AuthViewModel.self)!
            return RegistrationView(viewModel: viewModel)
        }
        container.register(RestorePasswordView.self) { resolver in
            let viewModel = resolver.resolve(AuthViewModel.self)!
            return RestorePasswordView(viewModel: viewModel)
        }
    }
}

final class AuthViewModelAssembly: Assembly {
    func assemble(container: Container) {
        container.register(AuthViewModel.self) { _ in
            AuthViewModel(service: container.resolve(AuthServiceProtocol.self)!,
                          coordinator: container.resolve((any AuthCoordinatorProtocol).self)!,
                          emailValidator: container.resolve(EmailValidating.self)!,
                          googleService: container.resolve(GoogleSignInServiceProtocol.self)!,
                          keychain: container.resolve(KeychainManagerProtocol.self)!
            )
        }
    }
}

final class AuthServicesAssembly: Assembly {
    func assemble(container: Container) {
        container.register(AuthServiceProtocol.self) { _ in
            AuthService()
        }
    }
}

final class AuthCoordinatorAssembly: Assembly {
    func assemble(container: Container) {
        container.register((any AuthCoordinatorProtocol).self) { resolver in
            return AuthCoordinator(container: container)
        }
    }
}

final class UtilsAssembly: Assembly {
    func assemble(container: Container) {
        container.register(EmailValidating.self) { _ in
            EmailValidator()
        }
        container.register(GoogleSignInServiceProtocol.self) { _ in
            GoogleSignInService()
        }
        container.register(KeychainManagerProtocol.self) { _ in
            KeychainManager()
        }
    }
}
