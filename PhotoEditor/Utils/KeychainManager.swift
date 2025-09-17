//
//  KeychainManager.swift
//  PhotoEditor
//
//  Created by Ivan Myrza on 13.09.2025.
//

import Foundation
import Security

protocol KeychainManagerProtocol {
    func save(_ string: String, forKey key: String) throws
    func readString(forKey key: String) throws -> String?
    func deleteString(forKey key: String) throws
}

final class KeychainManager: KeychainManagerProtocol {
    
    private let service = Bundle.main.bundleIdentifier ?? "com.example.app"
    
    // MARK: - Save
    
    func save(_ string: String, forKey key: String) throws {
        guard let data = string.data(using: .utf8) else { return }
        try saveData(data, forKey: key)
    }
    
    private func saveData(_ data: Data, forKey key: String) throws {
        try? deleteData(forKey: key)
        
        let query: [String: Any] = [
            kSecClass as String:          kSecClassGenericPassword,
            kSecAttrService as String:    service,
            kSecAttrAccount as String:    key,
            kSecValueData as String:      data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainError.unhandledError(status: status)
        }
    }
    
    // MARK: - Read
    
    func readString(forKey key: String) throws -> String? {
        guard let data = try readData(forKey: key) else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    private func readData(forKey key: String) throws -> Data? {
        let query: [String: Any] = [
            kSecClass as String:        kSecClassGenericPassword,
            kSecAttrService as String:  service,
            kSecAttrAccount as String:  key,
            kSecReturnData as String:   kCFBooleanTrue as Any,
            kSecMatchLimit as String:   kSecMatchLimitOne
        ]
        
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        switch status {
        case errSecSuccess:
            return item as? Data
        case errSecItemNotFound:
            return nil
        default:
            throw KeychainError.unhandledError(status: status)
        }
    }
    
    // MARK: - Delete
    
    func deleteString(forKey key: String) throws {
        try deleteData(forKey: key)
    }
    
    private func deleteData(forKey key: String) throws {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unhandledError(status: status)
        }
    }
}

enum KeychainError: LocalizedError {
    case unhandledError(status: OSStatus)

    var errorDescription: String? {
        switch self {
        case .unhandledError(let status):
            if #available(iOS 11.3, *) {
                if let msg = SecCopyErrorMessageString(status, nil) as String? {
                    return "Keychain error: \(msg) (\(status))"
                }
            }
            return "Keychain error with status: \(status)"
        }
    }
}
