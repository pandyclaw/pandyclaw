import Stripe from 'stripe';
import type { SubscriptionEvent } from './types';

function getStripe(): Stripe {
  const key = process.env['STRIPE_SECRET_KEY'];
  if (!key) throw new Error('STRIPE_SECRET_KEY not set');
  return new Stripe(key);
}

export async function handleWebhook(
  body: string,
  signature: string,
  onEvent: (event: SubscriptionEvent) => Promise<void>,
): Promise<void> {
  const stripe = getStripe();
  const webhookSecret = process.env['STRIPE_WEBHOOK_SECRET'];
  if (!webhookSecret) throw new Error('STRIPE_WEBHOOK_SECRET not set');

  const event = stripe.webhooks.constructEvent(body, signature, webhookSecret);

  const sub = (event.data.object as Stripe.Subscription);

  const mapped: SubscriptionEvent = {
    type: event.type === 'customer.subscription.created' ? 'created'
      : event.type === 'customer.subscription.updated' ? 'updated'
      : event.type === 'customer.subscription.deleted' ? 'cancelled'
      : 'payment_failed',
    customer_email: '', // resolve from customer object
    plan_id: sub.items?.data?.[0]?.price?.id ?? '',
    status: sub.status ?? 'unknown',
    timestamp: new Date().toISOString(),
  };

  await onEvent(mapped);
}
