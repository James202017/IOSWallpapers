import Foundation
import AuthenticationServices
import UIKit

/// Сервис аутентификации
@MainActor
class AuthService: NSObject, ObservableObject {
    static let shared = AuthService()
    
    @Published private(set) var currentUser: User?
    @Published private(set) var isAuthenticated = false
    @Published private(set) var isLoading = false
    
    private let userDefaults = UserDefaults.standard
    private let userKey = "current_user"
    private let deviceFingerprintKey = "device_fingerprint"
    
    private override init() {
        super.init()
        loadCachedUser()
    }
    
    // MARK: - Device Fingerprint
    
    var deviceFingerprint: String {
        if let existing = userDefaults.string(forKey: deviceFingerprintKey) {
            return existing
        }
        let newFingerprint = UUID().uuidString
        userDefaults.set(newFingerprint, forKey: deviceFingerprintKey)
        return newFingerprint
    }
    
    // MARK: - Sign In with Apple
    
    func signInWithApple() async {
        isLoading = true
        defer { isLoading = false }
        
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]
        
        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.performRequests()
    }
    
    func signInAnonymously() async {
        isLoading = true
        defer { isLoading = false }
        
        // Создаем анонимного пользователя с device fingerprint
        let user = User(
            id: deviceFingerprint,
            subscriptionStatus: .free,
            deviceFingerprint: deviceFingerprint
        )
        
        await saveUser(user)
        isAuthenticated = true
    }
    
    // MARK: - Sign Out
    
    func signOut() async {
        currentUser = nil
        isAuthenticated = false
        userDefaults.removeObject(forKey: userKey)
    }
    
    // MARK: - User Management
    
    private func loadCachedUser() {
        guard let data = userDefaults.data(forKey: userKey),
              let user = try? JSONDecoder().decode(User.self, from: data) else {
            return
        }
        currentUser = user
        isAuthenticated = true
    }
    
    private func saveUser(_ user: User) async {
        currentUser = user
        if let data = try? JSONEncoder().encode(user) {
            userDefaults.set(data, forKey: userKey)
        }
    }
    
    func updateUser(_ user: User) async {
        await saveUser(user)
    }
}

// MARK: - ASAuthorizationControllerDelegate

extension AuthService: ASAuthorizationControllerDelegate {
    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        Task { @MainActor in
            self.isLoading = false
            
            guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let appleIDToken = appleIDCredential.identityToken,
                  let tokenString = String(data: appleIDToken, encoding: .utf8) else {
                return
            }
            
            // Создаем пользователя на основе данных Apple
            let userId = appleIDCredential.user
            let email = appleIDCredential.email
            let fullName = appleIDCredential.fullName
            
            let displayName: String?
            if let givenName = fullName?.givenName {
                displayName = fullName?.familyName != nil
                    ? "\(givenName) \(fullName!.familyName!)"
                    : givenName
            } else {
                displayName = nil
            }
            
            let user = User(
                id: userId,
                email: email,
                displayName: displayName,
                deviceFingerprint: deviceFingerprint
            )
            
            await saveUser(user)
            isAuthenticated = true
            
            // TODO: Отправить токен на backend для валидации
            // await validateAppleToken(tokenString, userId: userId)
        }
    }
    
    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        Task { @MainActor in
            self.isLoading = false
            print("Apple Sign In error: \(error.localizedDescription)")
        }
    }
}

// MARK: - Sign In with Apple Button View

import SwiftUI

struct SignInWithAppleButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: "apple.logo")
                    .font(.title2)
                Text("Sign in with Apple")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.black)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
    }
}
