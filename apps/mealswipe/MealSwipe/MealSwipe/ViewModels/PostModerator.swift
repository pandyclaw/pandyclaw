import Foundation
import UIKit
import os

private let log = Logger(subsystem: "com.pandyclaw.MealSwipe", category: "moderation")

/// AI-powered post moderation using GPT-4o-mini vision.
/// Screens community post photos and captions before upload.
///
/// Checks:
///   1. Photo contains food (not random selfies, NSFW, memes, etc.)
///   2. Caption is appropriate (supplements existing ContentFilter)
///   3. Photo is resized to a reasonable size for upload
///
/// Cost: ~$0.0005 per post (well under 1 cent).
actor PostModerator {
    static let shared = PostModerator()

    private let apiKey = Secrets.openAIKey

    struct ModerationResult {
        let approved: Bool
        let reason: String?
    }

    /// Screen a photo + caption before allowing the post.
    /// Returns approved=true if content is safe to publish.
    func moderate(image: UIImage, caption: String) async -> ModerationResult {
        // 1. Text check first (free, no API call)
        if let textIssue = ContentFilter.check(caption) {
            return ModerationResult(approved: false, reason: textIssue.userMessage)
        }

        // 2. Photo check via GPT-4o-mini vision
        guard let photoResult = await checkPhoto(image) else {
            // API error — fail open (allow the post, don't block users on API issues)
            log.warning("Photo moderation API failed — allowing post")
            return ModerationResult(approved: true, reason: nil)
        }

        return photoResult
    }

    /// Screen a reply/comment text. Uses the existing ContentFilter
    /// (no GPT call — saves money since ContentFilter already catches
    /// threats, slurs, spam, NSFW, and drug solicitation).
    func moderateReply(replyText: String) -> ModerationResult {
        if let textIssue = ContentFilter.check(replyText) {
            return ModerationResult(approved: false, reason: textIssue.userMessage)
        }
        return ModerationResult(approved: true, reason: nil)
    }

    /// Resize image to max 800px on longest side and compress to JPEG.
    /// Reduces upload size and standardizes dimensions.
    func resizeForUpload(_ image: UIImage, maxDimension: CGFloat = 800) -> Data? {
        let scale: CGFloat
        if image.size.width > image.size.height {
            scale = min(1.0, maxDimension / image.size.width)
        } else {
            scale = min(1.0, maxDimension / image.size.height)
        }
        let newSize = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: 0.8)
    }

    // MARK: - Private

    private func checkPhoto(_ image: UIImage) async -> ModerationResult? {
        // Convert to small JPEG for the API (low detail mode)
        guard let jpegData = image.jpegData(compressionQuality: 0.5) else { return nil }
        let base64 = jpegData.base64EncodedString()

        guard !apiKey.isEmpty else {
            log.warning("No OpenAI API key configured — skipping photo moderation")
            return ModerationResult(approved: true, reason: nil)
        }

        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15

        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "max_tokens": 50,
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "text",
                            "text": """
                            Is this a photo of food, cooking, or a kitchen/dining scene? \
                            This is for a recipe app's community feed. Be lenient — \
                            accept food photos, plated dishes, cooking in progress, \
                            ingredients, kitchen scenes, dining tables, and restaurant photos. \
                            Only reject if the image is clearly NOT food-related (selfies without food, \
                            memes, screenshots, NSFW content, violence, or spam). \
                            Reply ONLY: APPROVE or REJECT: <brief reason>
                            """
                        ],
                        [
                            "type": "image_url",
                            "image_url": [
                                "url": "data:image/jpeg;base64,\(base64)",
                                "detail": "low"
                            ]
                        ]
                    ]
                ]
            ]
        ]

        guard let httpBody = try? JSONSerialization.data(withJSONObject: body) else { return nil }
        request.httpBody = httpBody

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let choices = json["choices"] as? [[String: Any]],
                  let message = choices.first?["message"] as? [String: Any],
                  let content = message["content"] as? String else {
                return nil
            }

            let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            if trimmed.hasPrefix("APPROVE") {
                log.info("Photo moderation: approved")
                return ModerationResult(approved: true, reason: nil)
            } else {
                let reason = content.replacingOccurrences(of: "REJECT:", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                log.notice("Photo moderation: rejected — \(reason, privacy: .private)")
                return ModerationResult(approved: false, reason: "This photo doesn't appear to be food-related. Please share a photo of your cook!")
            }
        } catch {
            log.error("Photo moderation request failed: \(error.localizedDescription, privacy: .private)")
            return nil
        }
    }
}
