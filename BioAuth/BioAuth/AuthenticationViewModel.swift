import Foundation
import LocalAuthentication
import SwiftUI
import Combine

class AuthenticationViewModel: ObservableObject {
    private let context = LAContext()
    private let authReason = "Для доступа к вашим заметкам"
    
    @Published var isAuthenticated = false
    @Published var authError: AuthError? = nil
    @Published var isAuthenticating = false
    
    enum AuthError: String, LocalizedError {
        case notAvailable = "Биометрия недоступна на этом устройстве"
        case notEnrolled = "Сначала настройте Face ID или Touch ID в Настройках"
        case userCancelled = "Аутентификация отменена"
        case fallback = "Используйте код-пароль устройства"
        case systemCancel = "Система прервала аутентификацию"
        case unknown = "Неизвестная ошибка"
        
        var errorDescription: String? { rawValue }
    }
    
    func authenticate() {
        guard isBiometryAvailable() else {
            authError = .notAvailable
            return
        }
        
        isAuthenticating = true
        authError = nil
        
        context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: authReason
        ) { [weak self] success, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isAuthenticating = false
                
                if success {
                    self.isAuthenticated = true
                    self.authError = nil
                } else {
                    self.authError = self.mapError(from: error as NSError?)
                }
            }
        }
    }
    
    func logout() {
        isAuthenticated = false
        authError = nil
    }
    
    // MARK: - Private helpers
    
    private func isBiometryAvailable() -> Bool {
        var error: NSError?
        let available = context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: &error
        )
        
        if !available, let biometryError = error {
            authError = mapError(from: biometryError)
        }
        
        return available
    }
    
    private func mapError(from error: NSError?) -> AuthError {
        guard let error = error else { return .unknown }
        
        switch LAError.Code(rawValue: error.code) {
        case .some(.biometryNotAvailable):
            return .notAvailable
        case .some(.biometryNotEnrolled):
            return .notEnrolled
        case .some(.userCancel):
            return .userCancelled
        case .some(.userFallback):
            return .fallback
        case .some(.systemCancel):
            return .systemCancel
        default:
            return .unknown
        }
    }
}
