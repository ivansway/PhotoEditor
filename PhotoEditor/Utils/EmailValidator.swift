//
//  EmailValidator.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 12.09.2025.
//

import Foundation

protocol EmailValidating {
    func isValid(email: String) -> Bool
}

struct EmailValidator: EmailValidating {
    func isValid(email: String) -> Bool {
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
    }
}
