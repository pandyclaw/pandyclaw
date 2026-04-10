import { welcome } from './emails.js';

// Rate limiter (in-memory, resets on cold start)
const ipMap = new Map();
const RATE_LIMIT = 20;
const RATE_WINDOW = 60 * 60 * 1000;

function isRateLimited(ip) {
  const now = Date.now();
  const entries = ipMap.get(ip) || [];
  const recent = entries.filter(t => now - t < RATE_WINDOW);
  if (recent.length >= RATE_LIMIT) return true;
  recent.push(now);
  ipMap.set(ip, recent);
  return false;
}

// Generate short referral code (matches Supabase function)
function generateCode() {
  const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
  let code = '';
  for (let i = 0; i < 8; i++) code += chars[Math.floor(Math.random() * chars.length)];
  return code;
}

export default async function handler(req, res) {
  if (req.method !== 'POST') return res.status(405).json({ error: 'Method not allowed' });

  const ip = req.headers['x-forwarded-for']?.split(',')[0]?.trim() || req.headers['x-real-ip'] || 'unknown';
  if (isRateLimited(ip)) return res.status(429).json({ error: 'Too many signups. Try again later.' });

  // Honeypot
  if (req.body?.website) return res.status(400).json({ error: 'Invalid submission' });

  const rawEmail = (req.body?.email || '').trim().toLowerCase();
  const referrerCode = (req.body?.ref || '').trim().toLowerCase() || null;
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  if (!rawEmail || !emailRegex.test(rawEmail)) return res.status(400).json({ error: 'Valid email required' });

  const RESEND_KEY = process.env.RESEND_API_KEY;
  if (!RESEND_KEY) return res.status(500).json({ error: 'Server misconfigured' });

  const headers = {
    'Authorization': `Bearer ${RESEND_KEY}`,
    'Content-Type': 'application/json',
  };

  try {
    // 1. Get or create Resend audience
    const audRes = await fetch('https://api.resend.com/audiences', { headers });
    const audiences = await audRes.json();
    let audienceId = audiences?.data?.[0]?.id;

    if (!audienceId) {
      const createRes = await fetch('https://api.resend.com/audiences', {
        method: 'POST', headers,
        body: JSON.stringify({ name: 'MealSwipe Waitlist' }),
      });
      audienceId = (await createRes.json()).id;
    }

    // 2. Check if already signed up
    const contactsRes = await fetch(`https://api.resend.com/audiences/${audienceId}/contacts`, { headers });
    const contacts = await contactsRes.json();
    const existing = (contacts?.data || []).find(c => c.email?.toLowerCase() === rawEmail);

    if (existing) {
      // Return their existing referral code so they can still share
      return res.status(200).json({
        success: true,
        message: "You're already on the list! Share your link to move up.",
        referralCode: existing.first_name || null, // We store code in first_name field
      });
    }

    // 3. Generate referral code
    const referralCode = generateCode();

    // 4. Add to Resend audience (store referral code in first_name for retrieval)
    await fetch(`https://api.resend.com/audiences/${audienceId}/contacts`, {
      method: 'POST', headers,
      body: JSON.stringify({
        email: rawEmail,
        first_name: referralCode,
        unsubscribed: false,
      }),
    });

    // 5. If referred, try to credit the referrer
    let referrerEmail = null;
    if (referrerCode) {
      const referrer = (contacts?.data || []).find(c => c.first_name === referrerCode);
      if (referrer) {
        referrerEmail = referrer.email;
        // Note: actual referral count tracking needs Supabase
        // For now we record the referral relationship in the welcome email
      }
    }

    // 6. Send welcome email with referral link
    const referralLink = `https://mealswiped.com/r/${referralCode}`;
    await fetch('https://api.resend.com/emails', {
      method: 'POST', headers,
      body: JSON.stringify({
        from: 'MealSwipe <hello@mealswiped.com>',
        to: rawEmail,
        subject: welcome.subject,
        html: welcome.html
          .replace('{{{REFERRAL_LINK}}}', referralLink)
          .replace('{{{REFERRAL_CODE}}}', referralCode),
      }),
    });

    // 7. If referred, notify the referrer
    if (referrerEmail) {
      await fetch('https://api.resend.com/emails', {
        method: 'POST', headers,
        body: JSON.stringify({
          from: 'MealSwipe <hello@mealswiped.com>',
          to: referrerEmail,
          subject: 'Someone joined MealSwipe from your link! 🎉',
          html: `<div style="font-family:-apple-system,sans-serif;max-width:520px;margin:0 auto;padding:40px 24px;background:#0A0A0A;">
            <h1 style="color:#FF6B35;font-size:24px;">Nice! You got a referral 🎉</h1>
            <p style="color:#ccc;font-size:15px;line-height:1.7;">Someone just joined MealSwipe using your link. Keep sharing to unlock rewards!</p>
            <p style="color:#888;font-size:13px;margin-top:8px;">Note: referrals count when the person downloads the app and creates their first recipe or meal plan.</p>
            <div style="background:#141414;border-radius:12px;padding:20px;margin:20px 0;border:1px solid #1F1F1F;">
              <p style="color:#888;font-size:13px;margin:0;">🥄 <b style="color:#fff">1 referral</b> — <i>Taste Tester</i> → Early access</p>
              <p style="color:#888;font-size:13px;margin:6px 0;">🍳 <b style="color:#fff">3 referrals</b> — <i>Home Cook</i> → 2 weeks Plus free</p>
              <p style="color:#888;font-size:13px;margin:6px 0;">🔪 <b style="color:#fff">5 referrals</b> — <i>Sous Chef</i> → 1 month Pro free</p>
              <p style="color:#888;font-size:13px;margin:6px 0;">👨‍🍳 <b style="color:#fff">10 referrals</b> — <i>Head Chef</i> → 2 months Pro free</p>
              <p style="color:#888;font-size:13px;margin:6px 0;">⭐ <b style="color:#fff">25 referrals</b> — <i>Executive Chef</i> → 6 months Pro</p>
              <p style="color:#888;font-size:13px;margin:6px 0;">🌟 <b style="color:#fff">50 referrals</b> — <i>Michelin Star</i> → 1 year Pro</p>
              <p style="color:#FF6B35;font-size:13px;margin:6px 0;font-weight:700;">🏆 <b>100 referrals</b> — <i>Certified Chef</i> → Lifetime Pro</p>
            </div>
            <p style="color:#888;font-size:14px;">— The MealSwipe Team</p>
          </div>`,
        }),
      });
    }

    return res.status(200).json({
      success: true,
      referralCode: referralCode,
      referralLink: referralLink,
    });
  } catch (err) {
    return res.status(500).json({ error: 'Failed to process signup' });
  }
}
