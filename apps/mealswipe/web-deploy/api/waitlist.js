import { welcome } from './emails.js';

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const { email } = req.body;
  if (!email || !email.includes('@')) {
    return res.status(400).json({ error: 'Valid email required' });
  }

  const RESEND_KEY = process.env.RESEND_API_KEY;
  if (!RESEND_KEY) {
    return res.status(500).json({ error: 'Server misconfigured' });
  }

  try {
    // 1. Add contact to Resend audience
    const audienceRes = await fetch('https://api.resend.com/audiences', {
      headers: { 'Authorization': `Bearer ${RESEND_KEY}` },
    });
    const audiences = await audienceRes.json();
    let audienceId = audiences?.data?.[0]?.id;

    // Create audience if none exists
    if (!audienceId) {
      const createRes = await fetch('https://api.resend.com/audiences', {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${RESEND_KEY}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ name: 'MealSwipe Waitlist' }),
      });
      const created = await createRes.json();
      audienceId = created.id;
    }

    // Add contact to audience
    await fetch(`https://api.resend.com/audiences/${audienceId}/contacts`, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${RESEND_KEY}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ email, unsubscribed: false }),
    });

    // 2. Send branded welcome email
    await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${RESEND_KEY}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        from: 'MealSwipe <hello@mealswiped.com>',
        to: email,
        subject: welcome.subject,
        html: welcome.html,
      }),
    });

    return res.status(200).json({ success: true });
  } catch (err) {
    return res.status(500).json({ error: 'Failed to process signup' });
  }
}
