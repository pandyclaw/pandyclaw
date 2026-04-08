import SwiftUI
import UIKit

/// Custom camera-permission priming sheet shown before the iOS cold
/// permission alert. Explains *why* MealSwipe wants camera access so
/// the user makes an informed decision rather than tapping "Don't
/// Allow" reflexively. Apps like Uber, Instagram, and Strava all use
/// this pattern; it typically doubles the grant rate vs. the cold
/// system prompt.
///
/// The parent view is responsible for actually calling
/// AVCaptureDevice.requestAccess(for: .video) after onContinue fires —
/// this sheet's only job is to show the explanation and get a yes/no.
struct CameraPrimerSheet: View {
    let onContinue: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.04).ignoresSafeArea()
            VStack(spacing: 22) {
                Spacer().frame(height: 12)
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.420, blue: 0.208),
                                    Color(red: 1.0, green: 0.702, blue: 0.278),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 72, height: 72)
                    Image(systemName: "camera.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(.white)
                }

                VStack(spacing: 8) {
                    Text("Allow camera access")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                    Text("MealSwipe uses the camera so you can take a photo of the meal you cooked to share with the community. Photos are only taken when you tap the shutter.")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 28)
                }

                VStack(alignment: .leading, spacing: 10) {
                    primerRow(icon: "checkmark.circle.fill", text: "Only used when you tap \"Take Photo\"")
                    primerRow(icon: "checkmark.circle.fill", text: "Photos are not uploaded until you tap Share")
                    primerRow(icon: "checkmark.circle.fill", text: "GPS metadata is removed before upload")
                }
                .padding(.horizontal, 24)

                Spacer()

                VStack(spacing: 12) {
                    Button {
                        onContinue()
                    } label: {
                        Text("Allow Camera")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color(red: 1.0, green: 0.420, blue: 0.208))
                            )
                    }
                    Button {
                        onCancel()
                    } label: {
                        Text("Not now")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func primerRow(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(.green)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.8))
            Spacer(minLength: 0)
        }
    }
}

/// Minimal UIImagePickerController wrapper for SwiftUI. Used by
/// PostCookView to offer a "Take Photo" option in addition to the
/// PhotosPicker library option. We keep PhotosPicker for the library
/// flow because it's the modern PhotoKit-aware path; this wrapper is
/// only for camera capture, which PhotosPicker does not support.
struct CameraPicker: UIViewControllerRepresentable {
    @Binding var imageData: Data?
    @Environment(\.dismiss) private var dismiss

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        // Fall back to the photo library if camera is unavailable
        // (e.g., simulator or a device with no camera). Without this
        // guard the controller crashes at runtime.
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera)
            ? .camera
            : .photoLibrary
        picker.allowsEditing = false
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ vc: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let image = info[.originalImage] as? UIImage,
               let data = image.jpegData(compressionQuality: 0.85) {
                parent.imageData = data
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
