import { NextRequest } from "next/server";
import { createRateLimiter } from "@/app/lib/rate-limit";
import { stripHtml } from "@/app/lib/sanitize";
import { generateAIResponse } from "@/app/lib/ai-response";

interface GenerateRequest {
  review_text: string;
  rating: number;
  business_name: string;
  tone: "professional" | "friendly" | "casual" | "empathetic";
}

const rateLimiter = createRateLimiter({ windowMs: 60 * 1000, max: 5 });

const validTones = ["professional", "friendly", "casual", "empathetic"] as const;

function getClientIp(request: NextRequest): string {
  const forwarded = request.headers.get("x-forwarded-for");
  if (forwarded) return forwarded.split(",")[0].trim();
  const realIp = request.headers.get("x-real-ip");
  if (realIp) return realIp.trim();
  return "anonymous";
}

// Multiple opener variations per tone to avoid repetitive responses
const openers = {
  professional: {
    positive: [
      "Thank you for your wonderful",
      "We sincerely appreciate your",
      "It's a pleasure to receive your",
      "We're honored by your",
    ],
    neutral: [
      "Thank you for taking the time to share",
      "We appreciate your candid",
      "We value your honest",
      "Thank you for your thoughtful",
    ],
    negative: [
      "Thank you for bringing this to our attention",
      "We sincerely apologize for",
      "We're sorry to learn about",
      "Your feedback is very important to us",
    ],
  },
  friendly: {
    positive: [
      "Wow, thank you so much for",
      "This just made our day!",
      "We're absolutely thrilled to hear",
      "You're the best! Thanks for",
    ],
    neutral: [
      "Hey, thanks for the honest feedback!",
      "We really appreciate you sharing",
      "Thanks for keeping it real with us!",
      "We hear you, and we appreciate",
    ],
    negative: [
      "We're really sorry to hear about",
      "Oh no, that's not the experience we want",
      "We feel terrible about",
      "We're sorry this happened",
    ],
  },
  casual: {
    positive: [
      "Thanks a ton for",
      "So glad you had a great time!",
      "Love hearing this!",
      "You rock! Thanks for",
    ],
    neutral: [
      "Appreciate the honest take!",
      "Fair points all around.",
      "Thanks for the real talk!",
      "Good to know!",
    ],
    negative: [
      "Ugh, that's not cool.",
      "Not gonna lie, that's on us.",
      "We dropped the ball here.",
      "Yeah, we hear you.",
    ],
  },
  empathetic: {
    positive: [
      "It truly means so much to us",
      "Reading your review warmed our hearts",
      "We're deeply grateful for",
      "Your kind words really touched our team",
    ],
    neutral: [
      "We completely understand where you're coming from",
      "Your perspective means a lot to us",
      "We hear you, and we genuinely appreciate",
      "Thank you for being open about",
    ],
    negative: [
      "We understand how frustrating this must have been",
      "We can only imagine how disappointing",
      "Your experience truly concerns us",
      "We feel for you, and we're sorry",
    ],
  },
};

const closers = {
  professional: {
    positive: [
      "We look forward to serving you again soon.",
      "Your patronage means a great deal to us.",
      "We hope to welcome you back in the near future.",
    ],
    neutral: [
      "We'd love the opportunity to exceed your expectations next time.",
      "Please don't hesitate to reach out to us directly.",
      "We're committed to continuous improvement.",
    ],
    negative: [
      "We'd like to make this right — please contact us directly at your earliest convenience.",
      "Your satisfaction is our top priority, and we'd like to resolve this personally.",
      "We've shared your feedback with our management team and are taking immediate steps.",
    ],
  },
  friendly: {
    positive: [
      "Can't wait to see you again soon!",
      "You're always welcome back!",
      "See you next time!",
    ],
    neutral: [
      "We'd love a chance to wow you next time! Drop us a line anytime.",
      "Give us another shot — we'll make it count!",
      "Next time's gonna be even better, promise!",
    ],
    negative: [
      "Please reach out to us directly — we'd love to turn this around for you!",
      "Let's make this right. Reach out anytime!",
      "We really want to fix this — DM us or call us!",
    ],
  },
  casual: {
    positive: [
      "See you next time!",
      "Catch you soon!",
      "Come back anytime!",
    ],
    neutral: [
      "Give us another shot — we'll make it worth it.",
      "Next time's on a whole new level.",
      "We're working on it. Come back soon.",
    ],
    negative: [
      "Hit us up directly and let's sort this out.",
      "Reach out and we'll fix it.",
      "Let's make it right — get in touch.",
    ],
  },
  empathetic: {
    positive: [
      "Moments like these remind us why we do what we do. Thank you.",
      "We genuinely look forward to creating more wonderful experiences for you.",
      "Your support means everything to our team.",
    ],
    neutral: [
      "We take your experience to heart, and we're dedicated to doing better.",
      "Please know that your feedback is driving real changes here.",
      "We truly want every visit to feel special — give us another chance.",
    ],
    negative: [
      "We want to personally make this right. Please reach out so we can take care of you.",
      "No one should leave feeling that way, and we take full responsibility.",
      "We'd be honored if you gave us the chance to restore your trust.",
    ],
  },
};

function pick<T>(arr: T[]): T {
  return arr[Math.floor(Math.random() * arr.length)];
}

function getSentiment(rating: number): "positive" | "neutral" | "negative" {
  if (rating >= 4) return "positive";
  if (rating === 3) return "neutral";
  return "negative";
}

function generateResponse(body: GenerateRequest): string {
  const { review_text, rating, business_name, tone } = body;
  const sentiment = getSentiment(rating);
  const reviewSnippet = review_text.slice(0, 60).trim();

  const opener = pick(openers[tone][sentiment]);
  const closer = pick(closers[tone][sentiment]);

  // Build the middle section contextually
  let middle = "";

  if (sentiment === "positive") {
    if (tone === "professional") {
      middle = `your ${rating}-star review of ${business_name}. We truly appreciate your kind words regarding "${reviewSnippet}..." — feedback like yours motivates our entire team to maintain the highest standards.`;
    } else if (tone === "friendly") {
      middle = `the amazing ${rating}-star review! We're so glad you enjoyed your experience at ${business_name}, especially "${reviewSnippet}..." — that really made our day!`;
    } else if (tone === "casual") {
      middle = `the ${rating} stars! So glad you had a great time at ${business_name} — "${reviewSnippet}..." love hearing that.`;
    } else {
      middle = `to hear about your experience at ${business_name}. Knowing that "${reviewSnippet}..." resonated with you is incredibly meaningful to our entire team.`;
    }
  } else if (sentiment === "neutral") {
    if (tone === "professional") {
      middle = `your experience at ${business_name}. We appreciate your feedback regarding "${reviewSnippet}..." and take it seriously.`;
    } else if (tone === "friendly") {
      middle = `We appreciate you sharing your thoughts on "${reviewSnippet}..." at ${business_name} — we're always looking to get better.`;
    } else if (tone === "casual") {
      middle = `We hear you on "${reviewSnippet}..." at ${business_name} — always trying to level up.`;
    } else {
      middle = `your experience at ${business_name}. We understand that "${reviewSnippet}..." didn't quite meet your expectations, and that matters to us deeply.`;
    }
  } else {
    if (tone === "professional") {
      middle = `and we sincerely apologize for your experience at ${business_name}. Your feedback regarding "${reviewSnippet}..." is important to us and has been shared with our management team.`;
    } else if (tone === "friendly") {
      middle = `your experience at ${business_name}. Your feedback about "${reviewSnippet}..." means a lot to us, and we want to make it right.`;
    } else if (tone === "casual") {
      middle = `We messed up on "${reviewSnippet}..." at ${business_name} — that's on us and we know it.`;
    } else {
      middle = `that your visit to ${business_name} fell short. We can only imagine how "${reviewSnippet}..." made you feel, and we take that to heart.`;
    }
  }

  return `${opener} ${middle} ${closer}`;
}

export async function POST(request: NextRequest) {
  try {
    const ip = getClientIp(request);
    const rateCheck = rateLimiter.check(ip);
    if (!rateCheck.allowed) {
      const retryAfter = Math.ceil(rateCheck.retryAfterMs / 1000);
      return Response.json(
        {
          error: "Rate limit exceeded. Please wait before generating another response.",
          retry_after: retryAfter,
        },
        { status: 429 }
      );
    }

    const body = (await request.json()) as GenerateRequest;

    if (!body.review_text || !body.business_name || !body.rating || !body.tone) {
      return Response.json(
        { error: "Missing required fields: review_text, rating, business_name, tone" },
        { status: 400 }
      );
    }

    // Sanitize inputs
    body.review_text = stripHtml(body.review_text);
    body.business_name = stripHtml(body.business_name);

    // Validate lengths
    if (body.review_text.length > 2000) {
      return Response.json(
        { error: "Review text must be 2000 characters or less." },
        { status: 400 }
      );
    }

    if (body.business_name.length > 100) {
      return Response.json(
        { error: "Business name must be 100 characters or less." },
        { status: 400 }
      );
    }

    if (body.rating < 1 || body.rating > 5 || !Number.isInteger(body.rating)) {
      return Response.json({ error: "Rating must be an integer between 1 and 5" }, { status: 400 });
    }

    if (!validTones.includes(body.tone)) {
      return Response.json(
        { error: "Tone must be professional, friendly, casual, or empathetic" },
        { status: 400 }
      );
    }

    // Simulate slight delay like a real API call
    await new Promise((resolve) => setTimeout(resolve, 800));

    // Try AI generation first, fall back to templates
    const aiResult = await generateAIResponse(body.review_text, body.rating, body.business_name, body.tone);
    const response = aiResult?.response ?? generateResponse(body);
    const source = aiResult?.source ?? "template";

    return Response.json({ response, source });
  } catch {
    return Response.json({ error: "Invalid request body" }, { status: 400 });
  }
}
