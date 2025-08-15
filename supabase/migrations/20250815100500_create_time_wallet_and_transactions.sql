-- Create time wallet and transactions
CREATE TABLE IF NOT EXISTS public.time_wallet (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  balance_hours numeric DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.time_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  amount_hours numeric NOT NULL,
  type text NOT NULL, -- 'credit','debit','refund','adjustment'
  reference text,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now()
);

-- RPC to transfer time atomically
CREATE OR REPLACE FUNCTION public.transfer_time(from_user uuid, to_user uuid, amount numeric, ref text)
RETURNS jsonb LANGUAGE plpgsql AS $$
DECLARE
  from_bal numeric;
BEGIN
  IF amount <= 0 THEN
    RAISE EXCEPTION 'amount must be > 0';
  END IF;
  SELECT balance_hours INTO from_bal FROM public.time_wallet WHERE user_id = from_user FOR UPDATE;
  IF from_bal IS NULL OR from_bal < amount THEN
    RAISE EXCEPTION 'insufficient balance';
  END IF;

  UPDATE public.time_wallet SET balance_hours = balance_hours - amount WHERE user_id = from_user;
  INSERT INTO public.time_transactions (user_id, amount_hours, type, reference) VALUES (from_user, -amount, 'debit', ref);

  INSERT INTO public.time_wallet (user_id, balance_hours) 
    VALUES (to_user, 0) 
    ON CONFLICT (user_id) DO UPDATE SET balance_hours = public.time_wallet.balance_hours + amount;

  INSERT INTO public.time_transactions (user_id, amount_hours, type, reference) VALUES (to_user, amount, 'credit', ref);

  RETURN jsonb_build_object('status','ok','amount',amount);
END;
$$;
