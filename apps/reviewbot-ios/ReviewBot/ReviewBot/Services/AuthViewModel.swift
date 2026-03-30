import AuthenticationServices
import Supabase
import SwiftUI

@Observable
final class AuthViewModel {
    var isAuthenticated = false
    var isGuest = false
    var userEmail: String?
    var isPro = false
    var isLoading = false
    var errorMessage: String?

    private var currentNonce: String?
    private let guestKey = "reviewbot-is-guest"

    init() {
        Task { await checkSession() }
    }

    @MainActor
    func checkSession() async {
        // Restore guest state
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

    func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let identityToken = credential.identityToken,
                  let tokenString = String(data: identityToken, encoding: .utf8) else {
                errorMessage = "Invalid Apple credential"
                return
            }

            Task { @MainActor in
                isLoading = true
                errorMessage = nil
                do {
                    let session = try await SupabaseManager.client.auth.signInWithIdToken(
                        credentials: .init(
                            provider: .apple,
                            idToken: tokenString
                        )
                    )
                    isAuthenticated = true
                    userEmail = session.user.email
                        ?? credential.email
                        ?? "Apple User"
                } catch {
                    errorMessage = error.localizedDescription
                }
                isLoading = false
            }

        case .failure(let error):
            if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                errorMessage = error.localizedDescription
            }
        }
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
}
