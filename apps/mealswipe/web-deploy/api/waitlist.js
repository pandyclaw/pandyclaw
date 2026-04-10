import { welcome } from './emails.js';

// Simple in-memory rate limiter (resets on cold start — fine for basic protection)
const ipMap = new Map();
const RATE_LIMIT = 20;
const RATE_WINDOW = 60 * 60 * 1000; // 1 hour

function isRateLimited(ip) {
  const now = Date.now();
  const entries = ipMap.get(ip) || [];
  const recent = entries.filter(t => now - t < RATE_WINDOW);
  if (recent.length >= RATE_LIMIT) return true;
  recent.push(now);
  ipMap.set(ip, recent);
  return false;
}

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  // Rate limit by IP
  const ip = req.headers['x-forwarded-for']?.split(',')[0]?.trim()
    || req.headers['x-real-ip']
    || 'unknown';
  if (isRateLimited(ip)) {
    return res.status(429).json({ error: 'Too many signups. Try again later.' });
  }

  // Honeypot — bots fill hidden fields, humans don't
  if (req.body?.website) {
    return res.status(400).json({ error: 'Invalid submission' });
  }

  const rawEmail = (req.body?.email || '').trim().toLowerCase();
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  if (!rawEmail || !emailRegex.test(rawEmail)) {
    return res.status(400).json({ error: 'Valid email required' });
  }

  const RESEND_KEY = process.env.RESEND_API_KEY;
  if (!RESEND_KEY) {
    return res.status(500).json({ error: 'Server misconfigured' });
  }

  const headers = {
    'Authorization': `Bearer ${RESEND_KEY}`,
    'Content-Type': 'application/json',
  };

  try {
    // 1. Get or create audience
    const audRes = await fetch('https://api.resend.com/audiences', { headers });
    const audiences = await audRes.json();
    let audienceId = audiences?.data?.[0]?.id;

    if (!audienceId) {
      const createRes = await fetch('https://api.resend.com/audiences', {
        method: 'POST',
        headers,
        body: JSON.stringify({ name: 'MealSwipe Waitlist' }),
      });
      const created = await createRes.json();
      audienceId = created.id;
    }

    // 2. Check if email already exists (prevent duplicates)
    const contactsRes = await fetch(
      `https://api.resend.com/audiences/${audienceId}/contacts`,
      { headers }
    );
    const contacts = await contactsRes.json();
    const existing = (contacts?.data || []).find(
      c => c.email?.toLowerCase() === rawEmail
    );

    if (existing) {
      return res.status(200).json({
        success: true,
        message: "You're already on the list! We'll notify you when we launch."
      });
    }

    // 3. Add new contact
    await fetch(`https://api.resend.com/audiences/${audienceId}/contacts`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ email: rawEmail, unsubscribed: false }),
    });

    // 4. Send branded welcome email
    await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers,
      body: JSON.stringify({
        from: 'MealSwipe <hello@mealswiped.com>',
        to: rawEmail,
        subject: welcome.subject,
        html: welcome.html,
      }),
    });

    return res.status(200).json({ success: true });
  } catch (err) {
    return res.status(500).json({ error: 'Failed to process signup' });
  }
}
