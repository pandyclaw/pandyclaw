import AuthenticationServices
import SwiftUI

struct LoginView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var showEmailAuth = false

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.07)
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Logo + branding
                VStack(spacing: 12) {
                    Image(systemName: "newspaper.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(Color(red: 0.06, green: 0.73, blue: 0.51))

                    Text("Pulse")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(.white)

                    Text("Your personalized news briefing\ncurated by AI")
                        .font(.subheadline)
                        .foregroundStyle(Color(red: 0.63, green: 0.63, blue: 0.67))
                        .multilineTextAlignment(.center)
                }

                Spacer()

                // Auth buttons
                VStack(spacing: 16) {
                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.email]
                    } onCompletion: { result in
                        switch result {
                        case .success:
                            Task { await auth.signInWithApple() }
                        case .failure(let error):
                            if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                                auth.errorMessage = error.localizedDescription
                            }
                        }
                    }
                    .signInWithAppleButtonStyle(.white)
                    .frame(height: 50)
                    .cornerRadius(12)

                    Button {
                        showEmailAuth = true
                    } label: {
                        HStack {
                            Image(systemName: "envelope.fill")
                            Text("Continue with Email")
                        }
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(red: 0.15, green: 0.15, blue: 0.17))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(red: 0.25, green: 0.25, blue: 0.29), lineWidth: 1)
                        )
                    }

                    if let error = auth.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(Color(red: 0.94, green: 0.27, blue: 0.27))
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 24)

                // Guest mode
                Button {
                    auth.continueAsGuest()
                } label: {
                    Text("Continue without account")
                        .font(.subheadline)
                        .foregroundStyle(Color(red: 0.63, green: 0.63, blue: 0.67))
                }
                .padding(.bottom, 32)
            }

            if auth.isLoading {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.5)
            }
        }
        .sheet(isPresented: $showEmailAuth) {
            EmailAuthView()
                .environment(auth)
        }
    }
}

struct EmailAuthView: View {
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var isSignUp = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.05, green: 0.05, blue: 0.07)
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    Text(isSignUp ? "Create Account" : "Sign In")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)

                    VStack(spacing: 12) {
                        TextField("Email", text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .padding()
                            .background(Color(red: 0.09, green: 0.09, blue: 0.11))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color(red: 0.25, green: 0.25, blue: 0.29), lineWidth: 1)
                            )

                        SecureField("Password", text: $password)
                            .textContentType(isSignUp ? .newPassword : .password)
                            .padding()
                            .background(Color(red: 0.09, green: 0.09, blue: 0.11))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color(red: 0.25, green: 0.25, blue: 0.29), lineWidth: 1)
                            )
                    }

                    Button {
                        Task {
                            if isSignUp {
                                await auth.signUpWithEmail(email: email, password: password)
                            } else {
                                await auth.signInWithEmail(email: email, password: password)
                            }
                            if auth.isAuthenticated { dismiss() }
                        }
                    } label: {
                        Text(isSignUp ? "Create Account" : "Sign In")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(red: 0.06, green: 0.73, blue: 0.51))
                            .cornerRadius(12)
                    }
                    .disabled(email.isEmpty || password.isEmpty)

                    if let error = auth.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(Color(red: 0.94, green: 0.27, blue: 0.27))
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        isSignUp.toggle()
                    } label: {
                        Text(isSignUp ? "Already have an account? Sign In" : "Don't have an account? Create one")
                            .font(.subheadline)
                            .foregroundStyle(Color(red: 0.06, green: 0.73, blue: 0.51))
                    }
                }
                .padding(24)

                if auth.isLoading {
                    Color.black.opacity(0.5)
                        .ignoresSafeArea()
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.5)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color(red: 0.63, green: 0.63, blue: 0.67))
                }
            }
        }
        .presentationDetents([.medium])
    }
}
