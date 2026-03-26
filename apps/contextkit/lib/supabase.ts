import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || 'https://odfuuzhinutjnprfavdq.supabase.co';
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9kZnV1emhpbnV0am5wcmZhdmRxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ1MDIxNjEsImV4cCI6MjA5MDA3ODE2MX0.n3gqpOaLgyAl637jcmpAoycmY5THW8GUERBLHMy4RSo';

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
