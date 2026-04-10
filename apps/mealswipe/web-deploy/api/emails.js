// Email templates for MealSwipe waitlist sequence
// Called by /api/waitlist.js for welcome, and manually via
// Resend dashboard or cron for the rest.

const BRAND = '#FF6B35';
const BG = '#0A0A0A';

function layout(content) {
  return `
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head>
<body style="margin:0;padding:0;background:${BG};font-family:-apple-system,BlinkMacSystemFont,sans-serif;">
<div style="max-width:560px;margin:0 auto;padding:40px 24px;">
  <div style="text-align:center;margin-bottom:32px;">
    <span style="color:${BRAND};font-size:24px;font-weight:800;letter-spacing:-0.5px;">MealSwipe</span>
  </div>
  <div style="background:#141414;border-radius:16px;padding:32px 28px;border:1px solid #1F1F1F;">
    ${content}
  </div>
  <div style="text-align:center;margin-top:24px;font-size:12px;color:#666;">
    <a href="https://mealswiped.com" style="color:${BRAND};text-decoration:none;">mealswiped.com</a>
    <br><br>
    <a href="{{{RESEND_UNSUBSCRIBE_URL}}}" style="color:#666;text-decoration:underline;">Unsubscribe</a>
  </div>
</div>
</body>
</html>`;
}

export const welcome = {
  subject: "You're on the MealSwipe waitlist!",
  html: layout(`
    <h1 style="color:#fff;font-size:24px;margin:0 0 16px;">Welcome!</h1>
    <p style="color:#ccc;font-size:15px;line-height:1.7;">
      You're on the list. We'll email you the moment MealSwipe launches on iOS.
    </p>
    <p style="color:#ccc;font-size:15px;line-height:1.7;">Here's what you'll get:</p>
    <table style="width:100%;border-collapse:collapse;margin:16px 0;">
      <tr><td style="padding:10px 0;border-bottom:1px solid #1F1F1F;">
        <span style="font-size:20px;">👆</span>
        <span style="color:#fff;font-size:14px;font-weight:600;margin-left:8px;">Swipe to Discover</span>
        <br><span style="color:#888;font-size:13px;margin-left:36px;">1,500 recipes across 23 cuisines</span>
      </td></tr>
      <tr><td style="padding:10px 0;border-bottom:1px solid #1F1F1F;">
        <span style="font-size:20px;">⚠️</span>
        <span style="color:#fff;font-size:14px;font-weight:600;margin-left:8px;">Allergen Intelligence</span>
        <br><span style="color:#888;font-size:13px;margin-left:36px;">13 dietary filters backed by real data</span>
      </td></tr>
      <tr><td style="padding:10px 0;border-bottom:1px solid #1F1F1F;">
        <span style="font-size:20px;">🥘</span>
        <span style="color:#fff;font-size:14px;font-weight:600;margin-left:8px;">Smart Pantry</span>
        <br><span style="color:#888;font-size:13px;margin-left:36px;">Find recipes with what you already have</span>
      </td></tr>
      <tr><td style="padding:10px 0;">
        <span style="font-size:20px;">📅</span>
        <span style="color:#fff;font-size:14px;font-weight:600;margin-left:8px;">Meal Prep Planner</span>
        <br><span style="color:#888;font-size:13px;margin-left:36px;">Plan your week + auto grocery lists</span>
      </td></tr>
    </table>
    <p style="color:#888;font-size:14px;line-height:1.6;">We're putting the finishing touches on the app. <a href="https://mealswiped.com/status" style="color:${BRAND};">Check your waitlist status and referral progress →</a></p>
    <div style="background:#0A0A0A;border-radius:12px;padding:20px;margin:20px 0;border:1px solid ${BRAND}33;">
      <h3 style="color:${BRAND};font-size:16px;margin:0 0 10px;">Move up the waitlist</h3>
      <p style="color:#aaa;font-size:14px;line-height:1.6;margin:0 0 12px;">Share your personal link and unlock rewards:</p>
      <div style="background:#1F1F1F;border-radius:8px;padding:12px;margin-bottom:12px;text-align:center;">
        <a href="{{{REFERRAL_LINK}}}" style="color:${BRAND};font-size:15px;font-weight:700;text-decoration:none;">{{{REFERRAL_LINK}}}</a>
      </div>
      <p style="color:#666;font-size:11px;margin-bottom:10px;">Referrals count when the person downloads the app and actually uses it.</p>
      <table style="width:100%;font-size:13px;color:#888;">
        <tr><td style="padding:4px 0;">🥄 1 — <i>Taste Tester</i></td><td style="text-align:right;color:#fff;">Early access</td></tr>
        <tr><td style="padding:4px 0;">🍳 3 — <i>Home Cook</i></td><td style="text-align:right;color:#fff;">2 weeks Plus</td></tr>
        <tr><td style="padding:4px 0;">🔪 5 — <i>Sous Chef</i></td><td style="text-align:right;color:#fff;">1 month Pro</td></tr>
        <tr><td style="padding:4px 0;">👨‍🍳 10 — <i>Head Chef</i></td><td style="text-align:right;color:#fff;">2 months Pro</td></tr>
        <tr><td style="padding:4px 0;">⭐ 25 — <i>Executive Chef</i></td><td style="text-align:right;color:#fff;">6 months Pro</td></tr>
        <tr><td style="padding:4px 0;">🏆 50 — <i>Certified Chef</i></td><td style="text-align:right;color:#fff;">1 year Pro</td></tr>
        <tr><td style="padding:4px 0;color:${BRAND};font-weight:700;">⭐ 100 — <i>Michelin Star</i></td><td style="text-align:right;color:${BRAND};font-weight:700;">Lifetime Pro</td></tr>
      </table>
    </div>
  `),
};

export const featurePreview = {
  subject: "A sneak peek inside MealSwipe",
  html: layout(`
    <h1 style="color:#fff;font-size:24px;margin:0 0 16px;">Here's what's cooking</h1>
    <p style="color:#ccc;font-size:15px;line-height:1.7;">
      Thanks for joining the waitlist. Here's a closer look at what MealSwipe does differently:
    </p>
    <div style="background:#0A0A0A;border-radius:12px;padding:20px;margin:20px 0;">
      <h3 style="color:${BRAND};font-size:16px;margin:0 0 8px;">Allergen filters you can actually trust</h3>
      <p style="color:#aaa;font-size:14px;line-height:1.6;margin:0;">
        Most recipe apps hand-label "gluten-free" — and get it wrong. We analyze every ingredient against a 1,541-entry canonical dictionary. When we say gluten-free, every ingredient was checked.
      </p>
    </div>
    <div style="background:#0A0A0A;border-radius:12px;padding:20px;margin:20px 0;">
      <h3 style="color:${BRAND};font-size:16px;margin:0 0 8px;">Your pantry actually works</h3>
      <p style="color:#aaa;font-size:14px;line-height:1.6;margin:0;">
        Add "tomato" to your pantry and it matches recipes calling for "roma tomatoes, diced." Smart matching with parent ingredients and substitutes.
      </p>
    </div>
    <div style="background:#0A0A0A;border-radius:12px;padding:20px;margin:20px 0;">
      <h3 style="color:${BRAND};font-size:16px;margin:0 0 8px;">23 cuisines, for real</h3>
      <p style="color:#aaa;font-size:14px;line-height:1.6;margin:0;">
        Italian, Japanese, Ethiopian, Peruvian, Korean, Moroccan, and 17 more. With correct spellings, real ingredients, and honest descriptions.
      </p>
    </div>
    <p style="color:#888;font-size:14px;">We'll show you more soon. Hang tight.</p>
  `),
};

export const recipeTeaser = {
  subject: "3 recipes you'll want to cook this week",
  html: layout(`
    <h1 style="color:#fff;font-size:24px;margin:0 0 16px;">This week's picks</h1>
    <p style="color:#ccc;font-size:15px;line-height:1.7;">
      Here's a taste of what's waiting for you in MealSwipe:
    </p>
    <div style="border-bottom:1px solid #1F1F1F;padding:16px 0;">
      <h3 style="color:#fff;font-size:16px;margin:0;">🇯🇵 Tonkotsu Ramen</h3>
      <p style="color:#888;font-size:13px;margin:4px 0 0;">Rich pork bone broth simmered for hours, silky noodles, soft-boiled egg. 45 min.</p>
    </div>
    <div style="border-bottom:1px solid #1F1F1F;padding:16px 0;">
      <h3 style="color:#fff;font-size:16px;margin:0;">🇲🇽 Birria de Res</h3>
      <p style="color:#888;font-size:13px;margin:4px 0 0;">Rich, spicy braised beef stew from Jalisco. The kind of recipe that makes a kitchen smell incredible. 2 hrs.</p>
    </div>
    <div style="padding:16px 0;">
      <h3 style="color:#fff;font-size:16px;margin:0;">🇬🇷 Spanakopita</h3>
      <p style="color:#888;font-size:13px;margin:4px 0 0;">Flaky phyllo pastry filled with spinach, feta, and herbs. Perfect appetizer or light lunch. 50 min.</p>
    </div>
    <p style="color:#888;font-size:14px;margin-top:16px;">These (and 1,497 more) are waiting in MealSwipe.</p>
  `),
};

export const launchDay = {
  subject: "MealSwipe is LIVE on the App Store!",
  html: layout(`
    <h1 style="color:#fff;font-size:28px;margin:0 0 16px;">We're live! 🎉</h1>
    <p style="color:#ccc;font-size:16px;line-height:1.7;">
      MealSwipe is now available on the iOS App Store. You were one of the first to sign up — thank you.
    </p>
    <div style="text-align:center;margin:28px 0;">
      <a href="https://apps.apple.com/app/mealswipe/id__APP_ID__" style="display:inline-block;background:${BRAND};color:#fff;font-size:18px;font-weight:700;padding:16px 36px;border-radius:100px;text-decoration:none;">
        Download MealSwipe
      </a>
    </div>
    <p style="color:#888;font-size:14px;line-height:1.6;">
      Free to use. 1,500 recipes, 23 cuisines, 13 allergen filters, smart pantry, meal prep planner, and a community of home cooks.
    </p>
    <p style="color:#888;font-size:14px;">Happy cooking,<br>The MealSwipe Team</p>
  `),
};
