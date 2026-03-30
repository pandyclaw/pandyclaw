import SwiftUI

// MARK: - Keyboard Dismissal

extension View {
    /// Dismiss the keyboard programmatically.
    func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
    }

    /// Attach a tap gesture that dismisses the keyboard.
    func dismissKeyboardOnTap() -> some View {
        self.onTapGesture {
            hideKeyboard()
        }
    }
}
