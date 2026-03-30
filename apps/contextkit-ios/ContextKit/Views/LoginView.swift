import AuthenticationServices
import SwiftUI

struct LoginView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var showEmailAuth = false

    var body: some View {
        ZStack {
            Theme.background
                .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Logo + branding
                VStack(spacing: 12) {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .font(.system(size: 64))
                        .foregroundStyle(Theme.emerald)

                    Text("ContextKit")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(.white)

                    Text("Pack your codebase into\nAI-ready context")
                        .font(.subheadline)
                        .foregroundStyle(Theme.zinc400)
                        .multilineTextAlignment(.center)
                }

                Spacer()

                // Auth buttons
                VStack(spacing: 16) {
                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.email]
                    } onCompletion: { result in
                        Task { await auth.handleAppleSignIn(result) }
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
                        .background(Theme.zinc800)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Theme.zinc700, lineWidth: 1)
                        )
                    }

                    if let error = auth.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(Theme.danger)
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
                        .foregroundStyle(Theme.zinc400)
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
                Theme.background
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
                            .background(Theme.zinc900)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Theme.zinc700, lineWidth: 1)
                            )

                        SecureField("Password", text: $password)
                            .textContentType(isSignUp ? .newPassword : .password)
                            .padding()
                            .background(Theme.zinc900)
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Theme.zinc700, lineWidth: 1)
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
                            .background(Theme.emerald)
                            .cornerRadius(12)
                    }
                    .disabled(email.isEmpty || password.isEmpty)

                    if let error = auth.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(Theme.danger)
                            .multilineTextAlignment(.center)
                    }

                    Button {
                        isSignUp.toggle()
                    } label: {
                        Text(isSignUp ? "Already have an account? Sign In" : "Don't have an account? Create one")
                            .font(.subheadline)
                            .foregroundStyle(Theme.emerald)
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
                        .foregroundStyle(Theme.zinc400)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
