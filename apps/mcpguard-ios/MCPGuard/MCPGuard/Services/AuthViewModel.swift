import AuthenticationServices
import Supabase
import SwiftUI

@Observable
final class AuthViewModel {
    var isAuthenticated = false
    var isPro = false
    var userEmail: String?
    var isLoading = false
    var errorMessage: String?

    private var currentNonce: String?

    init() {
        Task { await checkSession() }
    }

    @MainActor
    func checkSession() async {
        do {
            let session = try await SupabaseManager.client.auth.session
            isAuthenticated = true
            userEmail = session.user.email
        } catch {
            isAuthenticated = false
            userEmail = nil
        }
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
            userEmail = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
