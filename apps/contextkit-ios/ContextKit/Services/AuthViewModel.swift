import AuthenticationServices
import CryptoKit
import Foundation
import Supabase

@Observable
final class AuthViewModel {
    var isAuthenticated = false
    var isGuest = false
    var isPro = false
    var userEmail: String?
    var isLoading = false
    var errorMessage: String?

    private var currentNonce: String?
    private let guestKey = "contextkit-is-guest"

    init() {
        Task { await checkSession() }
    }

    @MainActor
    func checkSession() async {
        if UserDefaults.standard.bool(forKey: guestKey) {
            isGuest = true
        }
        do {
            let session = try await SupabaseManager.client.auth.session
            isAuthenticated = true
            userEmail = session.user.email
        } catch {
            isAuthenticated = false
            userEmail = nil
        }
    }

    func continueAsGuest() {
        isGuest = true
        UserDefaults.standard.set(true, forKey: guestKey)
    }

    @MainActor
    func signUpWithEmail(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await SupabaseManager.client.auth.signUp(
                email: email, password: password
            )
            isAuthenticated = true
            userEmail = result.user.email
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    @MainActor
    func signInWithEmail(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let session = try await SupabaseManager.client.auth.signIn(
                email: email, password: password
            )
            isAuthenticated = true
            userEmail = session.user.email
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func prepareAppleSignIn() -> (nonce: String, hashedNonce: String) {
        let nonce = randomNonceString()
        currentNonce = nonce
        let hashed = SHA256.hash(data: Data(nonce.utf8))
            .compactMap { String(format: "%02x", $0) }
            .joined()
        return (nonce, hashed)
    }

    @MainActor
    func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) async {
        isLoading = true
        errorMessage = nil

        switch result {
        case .success(let auth):
            guard
                let credential = auth.credential as? ASAuthorizationAppleIDCredential,
                let tokenData = credential.identityToken,
                let idToken = String(data: tokenData, encoding: .utf8),
                let nonce = currentNonce
            else {
                errorMessage = "Invalid Apple credential"
                isLoading = false
                return
            }

            do {
                let session = try await SupabaseManager.client.auth.signInWithIdToken(
                    credentials: .init(provider: .apple, idToken: idToken, nonce: nonce)
                )
                isAuthenticated = true
                userEmail = session.user.email
            } catch {
                errorMessage = error.localizedDescription
            }

        case .failure(let error):
            if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                errorMessage = error.localizedDescription
            }
        }

        isLoading = false
    }

    @MainActor
    func signOut() async {
        do {
            try await SupabaseManager.client.auth.signOut()
            isAuthenticated = false
            isGuest = false
            userEmail = nil
            UserDefaults.standard.removeObject(forKey: guestKey)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func randomNonceString(length: Int = 32) -> String {
        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var random = [UInt8](repeating: 0, count: length)
        _ = SecRandomCopyBytes(kSecRandomDefault, random.count, &random)
        for byte in random {
            result.append(charset[Int(byte) % charset.count])
        }
        return result
    }
}
