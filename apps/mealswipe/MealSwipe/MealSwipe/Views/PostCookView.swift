import SwiftUI
import PhotosUI

struct PostCookView: View {
    @Environment(\.dismiss) private var dismiss
    var prefilledRecipe: Recipe? = nil
    let onPost: (CommunityPost) -> Void

    @State private var selectedRecipe: Recipe?
    @State private var caption: String = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var showRecipePicker = false
    /// Action sheet source picker — triggered by tapping the photo tile.
    /// Lets users choose between camera capture and photo library.
    @State private var showPhotoSourceDialog = false
    @State private var showCamera = false
    @State private var showLibraryPicker = false
    /// Inline error surfaced when the caption fails the client-side
    /// Community Guidelines filter (Apple 1.2) or when submission fails.
    @State private var submissionError: String?
    @State private var isSubmitting = false

    init(prefilledRecipe: Recipe? = nil, onPost: @escaping (CommunityPost) -> Void) {
        self.prefilledRecipe = prefilledRecipe
        self.onPost = onPost
        _selectedRecipe = State(initialValue: prefilledRecipe)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Photo — tapping the tile opens a confirmation
                        // dialog letting the user choose between taking a
                        // new photo with the camera or picking one from
                        // their library.
                        Button {
                            Haptics.light()
                            showPhotoSourceDialog = true
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(hex: 0x141414))
                                    .frame(height: 220)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .strokeBorder(Color(hex: 0x2A2A2A), style: StrokeStyle(lineWidth: 1, dash: [6]))
                                    )

                                if let data = photoData, let ui = UIImage(data: data) {
                                    Image(uiImage: ui)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(height: 220)
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                } else {
                                    VStack(spacing: 10) {
                                        Image(systemName: "camera.fill")
                                            .font(.title)
                                            .foregroundStyle(Color(hex: 0xFF6B35))
                                        Text("Add a photo")
                                            .font(.subheadline)
                                            .foregroundStyle(.white.opacity(0.7))
                                        Text("Tap to take a picture or choose one")
                                            .font(.caption2)
                                            .foregroundStyle(.white.opacity(0.45))
                                    }
                                }
                            }
                        }
                        .buttonStyle(.plain)

                        // Recipe selector
                        Button {
                            showRecipePicker = true
                        } label: {
                            HStack {
                                Image(systemName: "fork.knife")
                                    .foregroundStyle(Color(hex: 0xFF6B35))
                                Text(selectedRecipe?.name ?? "Pick a recipe")
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.5))
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(hex: 0x141414))
                            )
                        }

                        // Caption
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Caption")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.6))
                            TextField("How did it turn out?", text: $caption, axis: .vertical)
                                .lineLimit(3...6)
                                .foregroundStyle(.white)
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(hex: 0x141414))
                                )
                        }

                        // Inline validation error (content filter or submit failure)
                        if let submissionError {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(.red)
                                Text(submissionError)
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.9))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.red.opacity(0.15))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .strokeBorder(Color.red.opacity(0.4), lineWidth: 1)
                                    )
                            )
                        }

                        // Post button
                        Button {
                            postIt()
                        } label: {
                            HStack {
                                if isSubmitting {
                                    ProgressView().tint(.white)
                                }
                                Text(isSubmitting ? "Sharing..." : "Share with Community")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(selectedRecipe == nil ? Color(hex: 0x333333) : Color(hex: 0xFF6B35))
                            )
                        }
                        .disabled(selectedRecipe == nil || isSubmitting)

                        Spacer(minLength: 20)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("I made this")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            .sheet(isPresented: $showRecipePicker) {
                RecipePickerSheetSimple { r in
                    selectedRecipe = r
                }
            }
            .confirmationDialog(
                "Add a photo",
                isPresented: $showPhotoSourceDialog,
                titleVisibility: .visible
            ) {
                // Camera is offered even on simulator; CameraPicker
                // internally falls back to the library if the camera
                // is unavailable so there is no crash path.
                Button("Take Photo") {
                    showCamera = true
                }
                Button("Choose from Library") {
                    showLibraryPicker = true
                }
                if photoData != nil {
                    Button("Remove Photo", role: .destructive) {
                        photoData = nil
                        photoItem = nil
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(isPresented: $showCamera) {
                CameraPicker(imageData: $photoData)
                    .ignoresSafeArea()
            }
            .photosPicker(
                isPresented: $showLibraryPicker,
                selection: $photoItem,
                matching: .images
            )
            .onChange(of: photoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self) {
                        photoData = data
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func postIt() {
        guard let r = selectedRecipe else { return }

        // Client-side Community Guidelines filter (Apple 1.2).
        // Surface a specific, category-tagged error rather than a
        // silent dismiss so the user can fix their caption and retry.
        if let reason = ContentFilter.check(caption) {
            submissionError = reason.userMessage
            Haptics.medium()
            return
        }

        submissionError = nil
        isSubmitting = true
        Haptics.medium()
        let recipeID = r.id
        let recipeName = r.name
        let captionCopy = caption
        let data = photoData
        Task {
            if let post = await SupabaseManager.shared.createPost(
                recipeID: recipeID,
                recipeName: recipeName,
                caption: captionCopy,
                photoData: data
            ) {
                await MainActor.run {
                    onPost(post)
                    dismiss()
                }
            } else {
                await MainActor.run {
                    isSubmitting = false
                    submissionError = "Couldn't share this post. Please check your connection and try again, or review our Community Guidelines if you think your post was blocked by mistake."
                }
            }
        }
    }
}
