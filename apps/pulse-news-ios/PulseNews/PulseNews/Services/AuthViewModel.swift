import Foundation
import AuthenticationServices
import Supabase

@Observable
final class AuthViewModel {
    var isAuthenticated = false
    var isPro = false
    var user: User?
    var errorMessage: String?

    private let supabase = SupabaseManager.shared.client

    init() {
        Task { await checkSession() }
    }

    // MARK: - Session

    func checkSession() async {
        do {
            let session = try await supabase.auth.session
            self.user = session.user
            self.isAuthenticated = true
            await fetchProfile()
        } catch {
            self.isAuthenticated = false
            self.user = nil
            self.isPro = false
        }
    }

    // MARK: - Sign in with Apple

    func signInWithApple() async {
        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.email, .fullName]

        let nonce = randomNonce()

        do {
            let result = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<ASAuthorization, Error>) in
                let delegate = AppleSignInDelegate(continuation: continuation)
                let controller = ASAuthorizationController(authorizationRequests: [request])
                controller.delegate = delegate
                // Keep delegate alive until callback
                objc_setAssociatedObject(controller, "delegate", delegate, .OBJC_ASSOCIATION_RETAIN)
                controller.performRequests()
            }

            guard let credential = result.credential as? ASAuthorizationAppleIDCredential,
                  let identityTokenData = credential.identityToken,
                  let identityToken = String(data: identityTokenData, encoding: .utf8) else {
                self.errorMessage = "Failed to get Apple ID token"
                return
            }

            let session = try await supabase.auth.signInWithIdToken(
                credentials: .init(provider: .apple, idToken: identityToken, nonce: nonce)
            )
            self.user = session.user
            self.isAuthenticated = true
            self.errorMessage = nil
            await fetchProfile()
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    // MARK: - Sign Out

    func signOut() async {
        do {
            try await supabase.auth.signOut()
            self.user = nil
            self.isAuthenticated = false
            self.isPro = false
            self.errorMessage = nil
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    // MARK: - Profile

    private func fetchProfile() async {
        guard let userId = user?.id else { return }
        do {
            let response: [ProfileRow] = try await supabase
                .from("profiles")
                .select("subscription_tier")
                .eq("id", value: userId.uuidString)
                .execute()
                .value
            self.isPro = response.first?.subscriptionTier == "pro"
        } catch {
            self.isPro = false
        }
    }

    // MARK: - Helpers

    private func randomNonce(length: Int = 32) -> String {
        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        var remainingLength = length
        while remainingLength > 0 {
            let randoms: [UInt8] = (0..<16).map { _ in
                var random: UInt8 = 0
                _ = SecRandomCopyBytes(kSecRandomDefault, 1, &random)
                return random
            }
            for random in randoms {
                if remainingLength == 0 { break }
                if random < charset.count {
                    result.append(charset[Int(random)])
                    remainingLength -= 1
                }
            }
        }
        return result
    }
}

// MARK: - Apple Sign In Delegate

private final class AppleSignInDelegate: NSObject, ASAuthorizationControllerDelegate {
    let continuation: CheckedContinuation<ASAuthorization, Error>

    init(continuation: CheckedContinuation<ASAuthorization, Error>) {
        self.continuation = continuation
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        continuation.resume(returning: authorization)
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        continuation.resume(throwing: error)
    }
}

// MARK: - Profile Model

private struct ProfileRow: Decodable {
    let subscriptionTier: String?

    enum CodingKeys: String, CodingKey {
        case subscriptionTier = "subscription_tier"
    }
}
