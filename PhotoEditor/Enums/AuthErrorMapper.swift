//
//  AuthErrorMapper.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 17.09.2025.
//

import FirebaseAuth

enum AuthErrorMapper {
    static func map(_ error: Error) -> String {
        let nsError = error as NSError
        if let authCode = AuthErrorCode(rawValue: nsError.code) {
            switch authCode {
            case .emailAlreadyInUse:
                return "Этот email уже используется."
            case .invalidEmail:
                return "Неправильный формат email."
            case .weakPassword:
                return "Пароль слишком простой (минимум 6 символов)."
            case .networkError:
                return "Сетевая ошибка. Проверьте интернет."
            case .tooManyRequests:
                return "Слишком много попыток. Попробуйте позже."
            case .wrongPassword, .userNotFound:
                return "Неверная почта или пароль."
            default:
                return nsError.localizedDescription
            }
        } else {
            return "Неизвестная ошибка. Попробуйте снова."
        }
    }
}
