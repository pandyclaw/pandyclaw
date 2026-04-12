import SwiftUI
import PhotosUI
import AVFoundation

struct PostCookView: View {
    @Environment(\.dismiss) private var dismiss
    var prefilledRecipe: Recipe? = nil
    let onPost: (CommunityPost) -> Void

    /// Post source: an existing recipe from the curated catalog, or a
    /// custom recipe the user writes inline. User's choice is persisted
    /// as @State across the session but does not survive view dismissal.
    enum PostSource: String, CaseIterable, Identifiable {
        case catalog, custom
        var id: String { rawValue }
        var label: String { self == .catalog ? "From catalog" : "My own recipe" }
    }

    @State private var source: PostSource = .catalog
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
    /// Custom priming sheet shown before the iOS camera permission
    /// prompt for users whose status is .notDetermined. Doubles grant
    /// rates vs. the cold system alert.
    @State private var showCameraPrimer = false
    /// Shown when camera access has been previously denied and we
    /// want to direct the user to Settings to re-enable it.
    @State private var showCameraDeniedAlert = false
    /// Inline error surfaced when the caption fails the client-side
    /// Community Guidelines filter (Apple 1.2) or when submission fails.
    @State private var submissionError: String?
    @State private var isSubmitting = false

    // MARK: - Custom recipe draft fields

    @State private var customName: String = ""
    @State private var customCuisine: String = "Other"
    @State private var customMood: String = "Comforting"
    @State private var customPrepTime: Int = 10
    @State private var customCookTime: Int = 20
    @State private var customServings: Int = 2
    @State private var customDifficulty: Int = 1
    @State private var customIngredients: [UserIngredient] = [UserIngredient(amount: "", unit: "", name: "")]
    @State private var customSteps: [String] = [""]
    @State private var customAllergens: Set<Allergen> = []
    @State private var customAllergenNone: Bool = false

    private let cuisineOptions = [
        "Italian", "Japanese", "Mexican", "Chinese", "Indian", "American",
        "Thai", "Mediterranean", "Korean", "French", "Vietnamese", "Greek",
        "Spanish", "Middle Eastern", "Moroccan", "Other"
    ]
    private let moodOptions = ["Healthy", "Adventurous", "Comforting", "Quick"]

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

                        // Source picker: From catalog / My own recipe
                        Picker("", selection: $source) {
                            ForEach(PostSource.allCases) { s in
                                Text(s.label).tag(s)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: source) { _, _ in
                            Haptics.light()
                            submissionError = nil
                        }

                        if source == .catalog {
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
                        } else {
                            customRecipeForm
                        }

                        // Caption
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Caption")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.6))
                            TextField("How did it turn out?", text: $caption, axis: .vertical)
                                .lineLimit(3...6)
                                .onChange(of: caption) { _, new in
                                    if new.count > 500 { caption = String(new.prefix(500)) }
                                }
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
                                    .fill(canSubmit ? Color(hex: 0xFF6B35) : Color(hex: 0x333333))
                            )
                        }
                        .disabled(!canSubmit || isSubmitting)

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
                    requestCameraAccess()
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
            .sheet(isPresented: $showCameraPrimer) {
                CameraPrimerSheet(
                    onContinue: {
                        showCameraPrimer = false
                        AVCaptureDevice.requestAccess(for: .video) { granted in
                            DispatchQueue.main.async {
                                if granted {
                                    showCamera = true
                                } else {
                                    showCameraDeniedAlert = true
                                }
                            }
                        }
                    },
                    onCancel: {
                        showCameraPrimer = false
                    }
                )
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
            }
            .alert("Camera access needed", isPresented: $showCameraDeniedAlert) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Choose from Library instead") {
                    showLibraryPicker = true
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("To take a photo with the camera, enable camera access for MealSwipe in Settings. You can also choose an existing photo from your library.")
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

    // MARK: - Submission gating

    /// Computed enable-state for the Share button. Branches on the
    /// current source — catalog requires a selected recipe; custom
    /// requires a name, at least one ingredient, at least one step,
    /// and an allergen declaration (either specific tags or "none").
    private var canSubmit: Bool {
        if isSubmitting { return false }
        switch source {
        case .catalog:
            return selectedRecipe != nil
        case .custom:
            let hasName = !customName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            let hasIngredient = customIngredients.contains {
                !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            }
            let hasStep = customSteps.contains {
                !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            }
            let allergenDeclared = customAllergenNone || !customAllergens.isEmpty
            return hasName && hasIngredient && hasStep && allergenDeclared
        }
    }

    private func postIt() {
        guard !isSubmitting else { return }
        isSubmitting = true

        // Client-side Community Guidelines filter (Apple 1.2).
        if let reason = ContentFilter.check(caption) {
            isSubmitting = false
            submissionError = reason.userMessage
            Haptics.medium()
            return
        }

        // Food photo validation (Vision framework) — catches selfies
        // and clearly-non-food photos before upload. Fail-open on
        // Vision errors so we never block a legitimate upload because
        // of a decoder hiccup. If the user has no photo attached, we
        // skip the check entirely.
        if let data = photoData {
            Task {
                // Layer 1: On-device Vision check (free, instant)
                let result = await FoodPhotoValidator.validate(data)
                if case .rejected(let reason) = result {
                    await MainActor.run {
                        submissionError = reason
                        isSubmitting = false
                        Haptics.medium()
                    }
                    return
                }
                // Layer 2: GPT-4o-mini vision check (catches what Vision misses)
                if let image = UIImage(data: data) {
                    let modResult = await PostModerator.shared.moderate(image: image, caption: caption)
                    if !modResult.approved {
                        await MainActor.run {
                            submissionError = modResult.reason ?? "Photo not approved."
                            isSubmitting = false
                            Haptics.medium()
                        }
                        return
                    }
                }
                // Photo passed both checks — continue
                await MainActor.run {
                    switch source {
                    case .catalog: postCatalog()
                    case .custom:  postCustom()
                    }
                }
            }
            return
        }

        switch source {
        case .catalog:
            postCatalog()
        case .custom:
            postCustom()
        }
    }

    private func postCatalog() {
        guard let r = selectedRecipe else { return }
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

    private func postCustom() {
        // Filter the recipe fields too — any of them could contain a
        // CG violation. ContentFilter.check catches this when called,
        // but we surface a specific error here instead of a silent nil
        // return from SupabaseManager.
        if let reason = ContentFilter.check(customName) {
            submissionError = reason.userMessage
            return
        }
        for step in customSteps {
            if let reason = ContentFilter.check(step) {
                submissionError = reason.userMessage
                return
            }
        }

        // Build a UserRecipe from the draft fields. Skip empty
        // ingredient and step rows so trailing empty inputs don't
        // break the schema CHECK constraints.
        let draft = UserRecipe(
            id: "",
            userID: "",
            name: customName.trimmingCharacters(in: .whitespacesAndNewlines),
            cuisine: customCuisine == "Other" ? nil : customCuisine,
            mood: customMood,
            prepTime: customPrepTime,
            cookTime: customCookTime,
            servings: customServings,
            difficulty: customDifficulty,
            ingredients: customIngredients.filter {
                !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            },
            steps: customSteps
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty },
            allergens: customAllergenNone ? ["none"] : customAllergens.map { $0.rawValue }.sorted(),
            photoURL: nil,
            createdAt: Date()
        )

        submissionError = nil
        isSubmitting = true
        Haptics.medium()
        let captionCopy = caption
        let data = photoData
        Task {
            if let post = await SupabaseManager.shared.createUserRecipePost(
                draft,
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
                    submissionError = "Couldn't share this recipe. Please check your connection and try again, or review our Community Guidelines if you think something was blocked by mistake."
                }
            }
        }
    }

    // MARK: - Custom recipe form

    @ViewBuilder
    private var customRecipeForm: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Name
            labeledField("Recipe name") {
                TextField("e.g. Mom's Sunday Braise", text: $customName)
                    .foregroundStyle(.white)
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0x141414)))
            }

            // Cuisine + Mood
            HStack(spacing: 10) {
                labeledField("Cuisine") {
                    Menu {
                        ForEach(cuisineOptions, id: \.self) { c in
                            Button(c) { customCuisine = c }
                        }
                    } label: {
                        HStack {
                            Text(customCuisine).foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0x141414)))
                    }
                }
                labeledField("Mood") {
                    Menu {
                        ForEach(moodOptions, id: \.self) { m in
                            Button(m) { customMood = m }
                        }
                    } label: {
                        HStack {
                            Text(customMood).foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.5))
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0x141414)))
                    }
                }
            }

            // Time / servings / difficulty — compact row
            HStack(spacing: 10) {
                compactStepper("Prep", unit: "min", value: $customPrepTime, range: 0...240, step: 5)
                compactStepper("Cook", unit: "min", value: $customCookTime, range: 0...360, step: 5)
                compactStepper("Serves", unit: "", value: $customServings, range: 1...20, step: 1)
            }

            // Difficulty segmented
            labeledField("Difficulty") {
                Picker("", selection: $customDifficulty) {
                    Text("Easy").tag(1)
                    Text("Medium").tag(2)
                    Text("Hard").tag(3)
                }
                .pickerStyle(.segmented)
            }

            // Ingredients
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Ingredients")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.8))
                    Spacer()
                    Button {
                        withAnimation {
                            customIngredients.append(UserIngredient(amount: "", unit: "", name: ""))
                        }
                    } label: {
                        Label("Add", systemImage: "plus.circle.fill")
                            .font(.caption)
                            .foregroundStyle(Color(hex: 0xFF6B35))
                    }
                }
                ForEach($customIngredients) { $ing in
                    HStack(spacing: 6) {
                        TextField("1", text: $ing.amount)
                            .frame(width: 48)
                            .padding(8)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x141414)))
                        TextField("cup", text: $ing.unit)
                            .frame(width: 56)
                            .padding(8)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x141414)))
                        TextField("flour", text: $ing.name)
                            .padding(8)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x141414)))
                        if customIngredients.count > 1 {
                            Button {
                                withAnimation {
                                    customIngredients.removeAll { $0.id == ing.id }
                                }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.white.opacity(0.4))
                            }
                        }
                    }
                    .foregroundStyle(.white)
                }
            }

            // Steps
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Instructions")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.8))
                    Spacer()
                    Button {
                        withAnimation { customSteps.append("") }
                    } label: {
                        Label("Add", systemImage: "plus.circle.fill")
                            .font(.caption)
                            .foregroundStyle(Color(hex: 0xFF6B35))
                    }
                }
                ForEach(customSteps.indices, id: \.self) { i in
                    HStack(alignment: .top, spacing: 8) {
                        Text("\(i + 1)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(Color(hex: 0xFF6B35)))
                            .padding(.top, 10)
                        TextField("Describe this step…", text: $customSteps[i], axis: .vertical)
                            .lineLimit(2...6)
                            .foregroundStyle(.white)
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x141414)))
                        if customSteps.count > 1 {
                            Button {
                                withAnimation {
                                    _ = customSteps.remove(at: i)
                                }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.white.opacity(0.4))
                            }
                            .padding(.top, 10)
                        }
                    }
                }
            }

            // Allergen disclosure — REQUIRED (Community Guidelines Rule 4)
            VStack(alignment: .leading, spacing: 8) {
                Text("Allergens")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
                Text("Required. Check every allergen in this recipe, or tap \"No common allergens\" to confirm there are none.")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    withAnimation {
                        customAllergenNone.toggle()
                        if customAllergenNone { customAllergens.removeAll() }
                    }
                } label: {
                    HStack {
                        Image(systemName: customAllergenNone ? "checkmark.square.fill" : "square")
                            .foregroundStyle(customAllergenNone ? Color(hex: 0xFF6B35) : .white.opacity(0.5))
                        Text("No common allergens")
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x141414)))
                }

                if !customAllergenNone {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 6) {
                        ForEach(Allergen.allCases) { a in
                            allergenToggle(a)
                        }
                    }
                }
            }

            // Polish button — deterministic local formatter. See
            // RecipePolish.swift for the rule set. If you later add an
            // LLM-backed rewrite via a Supabase Edge Function, swap
            // the call here and keep the button label the same.
            Button {
                Haptics.light()
                withAnimation { applyPolish() }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                    Text("Polish my recipe")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(Color(hex: 0xFF6B35))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(Color(hex: 0xFF6B35).opacity(0.6), lineWidth: 1)
                )
            }

            Text("Polish formats your recipe to match the MealSwipe style: title-case the name, standardize measurements and units, and tidy up the step descriptions. It runs locally on your device.")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.45))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func allergenToggle(_ a: Allergen) -> some View {
        let on = customAllergens.contains(a)
        return Button {
            Haptics.light()
            if on { customAllergens.remove(a) } else { customAllergens.insert(a) }
        } label: {
            HStack {
                Image(systemName: on ? "checkmark.square.fill" : "square")
                    .foregroundStyle(on ? Color(hex: 0xFF6B35) : .white.opacity(0.5))
                Text(a.displayName)
                    .font(.system(size: 14))
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(8)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x141414)))
        }
    }

    private func labeledField<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
            content()
        }
    }

    private func compactStepper(_ label: String, unit: String, value: Binding<Int>, range: ClosedRange<Int>, step: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.55))
            HStack {
                Text("\(value.wrappedValue)\(unit.isEmpty ? "" : " ")\(unit)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Stepper("", value: value, in: range, step: step)
                    .labelsHidden()
                    .scaleEffect(0.75)
                    .frame(width: 74)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0x141414)))
        }
    }

    /// Branches on the current camera authorization status:
    /// - .notDetermined → show custom priming sheet, then request
    ///   permission only if the user taps "Allow". Priming roughly
    ///   doubles grant rates vs. a cold system prompt.
    /// - .authorized → show camera picker directly
    /// - .denied / .restricted → show an alert with a deep link to
    ///   Settings and an alternative path to the library picker
    private func requestCameraAccess() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            showCamera = true
        case .notDetermined:
            showCameraPrimer = true
        case .denied, .restricted:
            showCameraDeniedAlert = true
        @unknown default:
            showCameraPrimer = true
        }
    }

    private func applyPolish() {
        // Round-trip the draft through RecipePolish so the rule set
        // lives in one place and can be swapped for an LLM call later
        // without touching this view.
        let draft = UserRecipe(
            id: "",
            userID: "",
            name: customName,
            cuisine: nil,
            mood: nil,
            prepTime: customPrepTime,
            cookTime: customCookTime,
            servings: customServings,
            difficulty: customDifficulty,
            ingredients: customIngredients,
            steps: customSteps,
            allergens: [],
            photoURL: nil,
            createdAt: Date()
        )
        let polished = RecipePolish.polish(draft)
        customName = polished.name
        customIngredients = polished.ingredients
        customSteps = polished.steps
    }
}
