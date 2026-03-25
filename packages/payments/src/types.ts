export interface PricingTier {
  id: string;
  name: string;
  price_monthly: number;
  price_yearly: number;
  features: string[];
  stripe_price_id_monthly?: string;
  stripe_price_id_yearly?: string;
}

export interface SubscriptionEvent {
  type: 'created' | 'updated' | 'cancelled' | 'payment_failed';
  customer_email: string;
  plan_id: string;
  status: string;
  timestamp: string;
}

export const DEFAULT_TIERS: PricingTier[] = [
  {
    id: 'free', name: 'Free', price_monthly: 0, price_yearly: 0,
    features: ['Basic access', 'Community support', 'Limited usage'],
  },
  {
    id: 'pro', name: 'Pro', price_monthly: 9.99, price_yearly: 79,
    features: ['Full access', 'Priority support', 'Unlimited usage', 'API access'],
  },
];
