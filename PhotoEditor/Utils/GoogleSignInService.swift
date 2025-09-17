//
//  GoogleSignInService.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 13.09.2025.
//

import Foundation
import GoogleSignIn
import UIKit

protocol GoogleSignInServiceProtocol {
    var user: GIDGoogleUser? { get set }
    func signIn(completion: ((Result<GIDGoogleUser, Error>) -> Void)?)
    func signOut()
}

final class GoogleSignInService: GoogleSignInServiceProtocol, ObservableObject {
    @Published var user: GIDGoogleUser? = nil
    
    func signIn(completion: ((Result<GIDGoogleUser, Error>) -> Void)? = nil) {
        guard let rootViewController = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
            .first?.rootViewController else {
            print("Не удалось найти rootViewController")
            return
        }
        
        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { [weak self] result, error in
            if let error = error {
                print("Google Sign-In error: \(error.localizedDescription)")
                completion?(.failure(error))
                return
            }
            
            guard let user = result?.user else { return }
            self?.user = user
            
            if let idToken = user.idToken?.tokenString {
                print("ID Token: \(idToken)")
            }
            
            completion?(.success(user))
        }
    }
    
    func signOut() {
        GIDSignIn.sharedInstance.signOut()
        user = nil
        print("Пользователь вышел из Google")
    }
}
