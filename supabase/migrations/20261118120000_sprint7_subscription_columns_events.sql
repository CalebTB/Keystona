-- Sprint 7: server-side subscription state.
--
-- profiles gets four columns the RevenueCat webhook / sync-subscription write
-- with the service role. They are deliberately NOT added to the authenticated
-- column grant from 20261029130000, so clients can read (own row) but never write.
-- subscription_events is the webhook idempotency + audit log: RLS on, no client
-- policies, no client grants.

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS subscription_expires_at timestamptz,
  ADD COLUMN IF NOT EXISTS subscription_period text,
  ADD COLUMN IF NOT EXISTS subscription_product_id text,
  ADD COLUMN IF NOT EXISTS subscription_store text;

ALTER TABLE public.profiles
  ADD CONSTRAINT profiles_subscription_period_check
  CHECK (subscription_period IS NULL OR subscription_period IN ('trial', 'normal', 'intro'));

CREATE TABLE IF NOT EXISTS public.subscription_events (
  event_id    text PRIMARY KEY,
  user_id     uuid,
  type        text,
  received_at timestamptz NOT NULL DEFAULT now(),
  payload     jsonb
);
-- No FK to profiles on purpose: events for deleted/unknown users stay as audit rows.
CREATE INDEX IF NOT EXISTS idx_subscription_events_user ON public.subscription_events (user_id, received_at DESC);

ALTER TABLE public.subscription_events ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.subscription_events FROM PUBLIC, anon, authenticated;
GRANT ALL ON public.subscription_events TO service_role;

-- Rollback:
--   DROP TABLE IF EXISTS public.subscription_events;
--   ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_subscription_period_check,
--     DROP COLUMN IF EXISTS subscription_expires_at, DROP COLUMN IF EXISTS subscription_period,
--     DROP COLUMN IF EXISTS subscription_product_id, DROP COLUMN IF EXISTS subscription_store;
