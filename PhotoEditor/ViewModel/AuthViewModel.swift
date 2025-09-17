//
//  AuthViewModel.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 11.09.2025.
//

import Foundation
import GoogleSignIn
import GoogleSignInSwift
import FirebaseAuth
import SwiftUI

final class AuthViewModel: ObservableObject {
    
    /// Dependencies
    private let service: AuthServiceProtocol
    private let coordinator: any AuthCoordinatorProtocol
    private let emailValidator: EmailValidating
    private let googleService: GoogleSignInServiceProtocol
    private let keychain: KeychainManagerProtocol
    
    /// State
    @Published var bannerMessage: String? = nil
    @Published var isLoading: Bool = false
    @Published var bannerColor: BannerColorState = .blue
    @Published var isEmailValid: Bool = true
    @Published var user: GIDGoogleUser? = nil
    @Published var isLoggedIn: Bool = false
    @Published var navigationPath: NavigationPath = NavigationPath()
    
    @Published var titleText: String = ""
    @Published var emailPlaceholderText: String = "Введите ваш email"
    @Published var passwordPlaceholderText: String = ""
    @Published var primaryButtonText: String = ""
    @Published var secondaryButtonText: String = ""
    @Published var thirdButtonText: String = "Восстановить пароль"
    

    @Published var authViewState: AuthViewState = .loginView {
        didSet {
            titleText = authViewState == .loginView ? "Вход в приложение" : "Регистрация"
            passwordPlaceholderText = authViewState == .loginView ? "Введите пароль" : "Придумайте пароль"
            primaryButtonText = authViewState == .loginView ? "Войти" : "Зарегистрироваться"
            secondaryButtonText = authViewState == .loginView ? "Войти через Google" : "Уже есть аккаунт? Войти"
        }
    }

    /// Data
    @Published var emailText: String = "" {
        didSet {
            isEmailValid = emailValidator.isValid(email: emailText)
        }
    }
    @Published var passwordText: String = ""
    
    /// Init
    init(service: AuthServiceProtocol,
         coordinator: any AuthCoordinatorProtocol,
         emailValidator: EmailValidating,
         googleService: GoogleSignInServiceProtocol,
         keychain: KeychainManagerProtocol) {
        self.service = service
        self.coordinator = coordinator
        self.emailValidator = emailValidator
        self.googleService = googleService
        self.keychain = keychain
        self.isLoggedIn = service.isUserLoggedIn()
    }
    
//    // MARK: - Google Sign In
    func loginWithGoogle() {
        isLoading = true
        bannerMessage = nil
        
        googleService.signIn { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.isLoading = false
                
                switch result {
                case .success(let user):
                    self.user = user
                    
                    if let token = user.idToken?.tokenString {
                        do {
                            try self.keychain.save(token, forKey: "google_id_token")
                            self.bannerMessage = "Вход через Google выполнен"
                            self.bannerColor = .blue
                            self.isLoggedIn = true
                            print("Token сохранён в Keychain")
                        } catch {
                            self.bannerMessage = "Не удалось сохранить токен. Попробуйте снова."
                            self.bannerColor = .red
                            self.user = nil
                        }
                    }
                    
                case .failure(let error):
                    self.bannerMessage = error.localizedDescription
                    self.bannerColor = .red

                }
            }
        }
    }
    
    func logoutFromGoogle() {
        googleService.signOut()
        user = nil
        try? keychain.deleteString(forKey: "google_id_token")
        bannerMessage = "Вы вышли из Google"
        bannerColor = .blue
    }
    
    private func checkGoogleAuth() {
        if let token = try? keychain.readString(forKey: "google_id_token"),
           !token.isEmpty {
            GIDSignIn.sharedInstance.restorePreviousSignIn { [weak self] user, error in
                DispatchQueue.main.async {
                    if let user = user {
                        self?.user = user
                        self?.bannerMessage = "С возвращением, \(user.profile?.name ?? "")!"
                        self?.bannerColor = .blue
                    } else {
                        self?.bannerMessage = error?.localizedDescription
                        self?.user = nil
                        self?.bannerColor = .red
                    }
                }
            }
        }
    }
}

extension AuthViewModel {
    
    func performAuthWithFirebase() {
        switch authViewState {
        case .loginView:
            loginWithFirebase()
        case .registrationView:
            registerWithFirebase()
        }
    }
    
    func loginWithFirebase() {
        isLoading = true
        bannerMessage = nil

        service.signIn(email: emailText, password: passwordText) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false

                switch result {
                case .success(let authResult):
                    self.bannerMessage = "Вход выполнен успешно"
                    self.bannerColor = .blue
                    let user = authResult.user
                    self.isLoggedIn = true
                    print("Успешный вход: uid=\(user.uid), email=\(user.email ?? "nil")")

                case .failure(let error):
                    print("Ошибка входа: \(error.localizedDescription)")
                    self.bannerMessage = AuthErrorMapper.map(error)
                    self.bannerColor = .blue

                }
            }
        }
    }
    
    func registerWithFirebase() {
        isLoading = true
        bannerMessage = nil

        service.signUp(email: emailText, password: passwordText) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false

                switch result {
                case .success(let authResult):
                    self.bannerMessage = "Регистрация прошла успешно"
                    self.bannerColor = .blue
                    let user = authResult.user
                    self.isLoggedIn = true
                    print("Успешная регистрация: uid=\(user.uid), email=\(user.email ?? "nil")")

                case .failure(let error):
                    print("Ошибка регистрации: \(error.localizedDescription)")
                    self.bannerMessage = AuthErrorMapper.map(error)
                    self.bannerColor = .red
                }
            }
        }
    }
    
    func logoutWithFirebase() {
        do {
            try service.signOut()
            bannerMessage = "Вы вышли из аккаунта"
            bannerColor = .blue
        } catch {
            bannerMessage = "Ошибка при выходе из аккаунта."
            bannerColor = .red
        }
    }
    
    func resetPasswordWithFirebase() {
        isLoading = true
        bannerMessage = nil

        service.resetPassword(email: emailText) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false

                switch result {
                case .success:
                    self.bannerMessage = "Письмо для сброса пароля отправлено"
                    self.bannerColor = .blue
                    print("Запрос на сброс пароля отправлен")

                case .failure(let error):
                    print("Ошибка сброса пароля: \(error.localizedDescription)")
                    self.bannerMessage = AuthErrorMapper.map(error)
                    self.bannerColor = .red
                }
            }
        }
    }
    
    func returnToDefaultState() {
        emailText = ""
        passwordText = ""
    }
}
