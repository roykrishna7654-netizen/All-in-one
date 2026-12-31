# Supabase Edge Functions

Use Edge Functions for privileged operations (payment order creation, AI provider calls, moderation actions, OTP orchestration). Never put provider secret keys in VITE_ variables or browser code.

Deploy after installing Supabase CLI in a trusted environment:
`supabase functions deploy function-name`

Store secrets with `supabase secrets set PROVIDER_SECRET=...` (do not paste secrets into GitHub). For payment, verify provider webhook signatures server-side before updating `payments.status`. The starter does not pretend to process real payments.
