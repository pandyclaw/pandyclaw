import SwiftUI

enum SupportField: Hashable {
    case email
    case subject
    case message
}

struct SupportView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var email = ""
    @State private var subject = ""
    @State private var message = ""
    @State private var sending = false
    @State private var sent = false
    @State private var error: String?
    @FocusState private var focusedField: SupportField?

    let appName = "SignalBridge"
    let apiBaseURL = "https://signalbridge-phi.vercel.app"

    var body: some View {
        NavigationStack {
            Form {
                Section("Contact") {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .focused($focusedField, equals: .email)
                }
                Section("Details") {
                    TextField("Subject", text: $subject)
                        .focused($focusedField, equals: .subject)
                    TextEditor(text: $message)
                        .frame(minHeight: 120)
                        .focused($focusedField, equals: .message)
                }
                if let error {
                    Section { Text(error).foregroundColor(.red).font(.caption) }
                }
                if sent {
                    Section {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                            Text("Sent! We'll get back to you shortly.")
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Support")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(sending ? "Sending..." : "Send") {
                        let generator = UINotificationFeedbackGenerator()
                        Task {
                            await send()
                            if sent {
                                generator.notificationOccurred(.success)
                            }
                        }
                    }
                    .disabled(email.isEmpty || message.isEmpty || sending || sent)
                    .accessibilityLabel("Send support message")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                    .accessibilityLabel("Dismiss keyboard")
                }
            }
            .onAppear {
                if let userEmail = auth.userEmail { email = userEmail }
            }
        }
    }

    private func send() async {
        sending = true
        error = nil
        let device = "\(UIDevice.current.model) iOS \(UIDevice.current.systemVersion)"
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"

        guard let url = URL(string: "\(apiBaseURL)/api/support") else { return }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "email": email, "subject": subject, "message": message,
            "userId": auth.userEmail ?? "", "appVersion": version, "deviceInfo": device
        ]
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        do {
            let (_, response) = try await URLSession.shared.data(for: req)
            if (response as? HTTPURLResponse)?.statusCode == 200 { sent = true }
            else { self.error = "Failed to send. Try emailing support directly." }
        } catch {
            self.error = error.localizedDescription
        }
        sending = false
    }
}
