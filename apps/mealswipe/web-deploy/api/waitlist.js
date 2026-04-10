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

    // 2. Send welcome email
    await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${RESEND_KEY}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        from: 'MealSwipe <hello@mealswiped.com>',
        to: email,
        subject: "You're on the MealSwipe waitlist!",
        html: `
          <div style="font-family:-apple-system,BlinkMacSystemFont,sans-serif;max-width:520px;margin:0 auto;padding:40px 20px;color:#1a1a1a;">
            <h1 style="color:#FF6B35;font-size:28px;margin-bottom:16px;">Welcome to MealSwipe!</h1>
            <p style="font-size:16px;line-height:1.6;color:#444;">
              You're on the waitlist. We'll email you the moment MealSwipe launches on iOS.
            </p>
            <p style="font-size:16px;line-height:1.6;color:#444;">
              Here's what you'll get:
            </p>
            <ul style="font-size:15px;line-height:1.8;color:#444;">
              <li><strong>1,500 recipes</strong> across 23 world cuisines</li>
              <li><strong>13 dietary filters</strong> backed by real ingredient analysis</li>
              <li><strong>Smart pantry</strong> that finds recipes with what you have</li>
              <li><strong>Meal prep planner</strong> with auto-generated grocery lists</li>
            </ul>
            <p style="font-size:16px;line-height:1.6;color:#444;">
              In the meantime, check out <a href="https://mealswiped.com" style="color:#FF6B35;">mealswiped.com</a>.
            </p>
            <p style="font-size:14px;color:#999;margin-top:32px;">
              — The MealSwipe Team<br>
              <a href="https://mealswiped.com" style="color:#FF6B35;">mealswiped.com</a>
            </p>
          </div>
        `,
      }),
    });

    return res.status(200).json({ success: true });
  } catch (err) {
    return res.status(500).json({ error: 'Failed to process signup' });
  }
}
