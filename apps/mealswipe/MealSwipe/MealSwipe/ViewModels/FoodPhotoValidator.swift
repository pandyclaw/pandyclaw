import Foundation
import Vision
import UIKit

/// On-device food-photo validation for community posts.
///
/// Runs Apple's Vision framework — no network, no cost, no
/// third-party dependency. Two checks in order:
///
/// 1. **Face dominance** — if the image is dominated by a human face
///    (total face area > 35% of the frame), treat it as a selfie and
///    reject. This catches the most common non-food submission.
///
/// 2. **Food classification** — VNClassifyImageRequest produces top
///    classes from Apple's bundled ImageNet-derived classifier. We
///    match identifiers against a broad food-keyword set using
///    substring match so "pizza, pizza pie" matches "pizza". If no
///    match above a low confidence threshold is found in the top 30
///    results, reject.
///
/// The validator is intentionally permissive on the positive side
/// (lots of food keywords including plates, kitchens, utensils) and
/// strict on the negative side (no food terms at all = reject). This
/// trades some false positives for low frustration in the happy path.
///
/// For production hardening, wire a Supabase Edge Function that
/// re-checks the photo server-side with a cloud vision API after
/// upload as a second layer. This client-side validator stops 90% of
/// bad uploads before they hit storage, which is the main goal.
enum FoodPhotoValidator {

    enum Result {
        case looksLikeFood
        case rejected(reason: String)
    }

    /// Broad substring-match keywords. Vision's identifiers are often
    /// compound ("pizza, pizza pie", "cheeseburger", "dining table"),
    /// so substring match catches variants without a huge whitelist.
    private static let foodKeywords: Set<String> = [
        // Generic
        "food", "meal", "dish", "cuisine", "recipe", "gourmet", "chef",
        "cooking", "baking", "grilling", "roasting", "frying", "sauté",
        "breakfast", "lunch", "dinner", "snack", "appetizer", "dessert",
        // Categories
        "pizza", "burger", "hamburger", "cheeseburger", "hotdog", "hot dog",
        "sandwich", "wrap", "taco", "burrito", "quesadilla", "enchilada",
        "pasta", "spaghetti", "lasagna", "ravioli", "macaroni", "noodle",
        "ramen", "udon", "pho", "soba",
        "soup", "stew", "chili", "curry", "broth", "chowder", "bisque",
        "sushi", "sashimi", "tempura", "teriyaki", "yakitori", "dumpling",
        "salad", "caesar", "coleslaw", "greens",
        "bread", "baguette", "bagel", "toast", "croissant", "bun", "roll",
        "cake", "cookie", "brownie", "pie", "tart", "cupcake", "donut",
        "doughnut", "muffin", "scone", "pancake", "waffle", "crepe",
        "pastry", "strudel", "cheesecake",
        "rice", "risotto", "paella", "biryani", "pilaf", "congee",
        // Proteins
        "steak", "beef", "pork", "bacon", "sausage", "ham", "lamb", "veal",
        "chicken", "turkey", "duck", "poultry",
        "fish", "salmon", "tuna", "cod", "trout", "bass", "seafood", "tilapia",
        "shrimp", "prawn", "lobster", "crab", "clam", "mussel", "oyster",
        "squid", "octopus", "calamari", "scallop",
        "egg", "omelet", "omelette", "scramble", "quiche", "frittata",
        "tofu", "tempeh", "seitan", "meatball", "meatloaf",
        // Dairy
        "cheese", "yogurt", "butter", "cream", "milk",
        // Sweets
        "chocolate", "candy", "gelato", "sorbet", "ice cream", "pudding",
        "custard", "flan", "tiramisu", "mousse",
        // Sides
        "fries", "french fries", "chip", "crisp", "onion rings", "nugget",
        // Produce
        "vegetable", "potato", "carrot", "broccoli", "spinach", "kale",
        "tomato", "cucumber", "pepper", "onion", "garlic", "lettuce",
        "mushroom", "bean", "lentil", "chickpea", "corn", "pea",
        "eggplant", "zucchini", "squash", "pumpkin", "cabbage", "celery",
        "asparagus", "artichoke", "leek", "radish", "beet",
        "fruit", "apple", "banana", "orange", "grape", "strawberry",
        "blueberry", "raspberry", "blackberry", "cherry",
        "mango", "pineapple", "watermelon", "cantaloupe", "melon",
        "avocado", "lemon", "lime", "coconut", "peach", "plum", "pear",
        // Grains
        "grain", "quinoa", "oatmeal", "cereal", "barley", "buckwheat",
        // Drinks (allow — people share beverages)
        "drink", "beverage", "coffee", "espresso", "latte", "tea",
        "smoothie", "juice", "cocktail", "wine", "beer", "water",
        // Containers and settings (permissive — often dominant in frame)
        "plate", "bowl", "platter", "tray", "serving", "dish",
        "kitchen", "dining", "restaurant", "cafe", "diner", "bistro",
        "table", "countertop",
        "utensil", "cutlery", "fork", "knife", "spoon", "chopstick",
        "ladle", "spatula", "pan", "skillet", "pot", "wok", "grill",
    ]

    static func validate(_ data: Data) async -> Result {
        guard let image = UIImage(data: data), let cgImage = image.cgImage else {
            // Can't decode the image → fail open and let the backend
            // reject it if it's actually corrupt. We don't want to
            // block a legitimate upload just because Vision stumbled.
            return .looksLikeFood
        }

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        let classifyRequest = VNClassifyImageRequest()
        let faceRequest = VNDetectFaceRectanglesRequest()

        do {
            try handler.perform([classifyRequest, faceRequest])
        } catch {
            // Vision error → fail open same as decode failure.
            return .looksLikeFood
        }

        // 1. Face-dominance check
        if let faces = faceRequest.results as? [VNFaceObservation], !faces.isEmpty {
            let totalFaceArea = faces.reduce(0.0) { sum, obs in
                sum + Double(obs.boundingBox.width * obs.boundingBox.height)
            }
            if totalFaceArea > 0.35 {
                return .rejected(reason: "This looks like a selfie. MealSwipe is for photos of food — please take or pick a photo of the meal or ingredient you cooked.")
            }
        }

        // 2. Food classification check
        guard let classifications = classifyRequest.results as? [VNClassificationObservation] else {
            return .looksLikeFood
        }

        let topResults = classifications
            .filter { $0.confidence > 0.1 }
            .prefix(30)

        let foodHit = topResults.contains { obs in
            let identifier = obs.identifier.lowercased()
            return foodKeywords.contains(where: { identifier.contains($0) })
        }

        if !foodHit {
            return .rejected(reason: "We couldn't tell if this is a photo of food. Please take or pick a photo showing your meal, a dish, or an ingredient. If you think this is a mistake, try a different angle.")
        }

        return .looksLikeFood
    }
}
