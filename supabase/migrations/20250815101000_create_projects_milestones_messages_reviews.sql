-- Projects and milestones
CREATE TABLE IF NOT EXISTS public.projects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text,
  description text,
  buyer_id uuid REFERENCES auth.users(id),
  provider_id uuid REFERENCES auth.users(id),
  status text DEFAULT 'open', -- open, in_progress, completed, canceled
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.milestones (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid REFERENCES public.projects(id) ON DELETE CASCADE,
  title text,
  description text,
  amount_time numeric DEFAULT 0,
  amount_money numeric DEFAULT 0,
  status text DEFAULT 'pending', -- 'pending','released','disputed'
  created_at timestamptz DEFAULT now()
);

-- Messages and conversations
CREATE TABLE IF NOT EXISTS public.conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.conversation_participants (
  conversation_id uuid REFERENCES public.conversations(id) ON DELETE CASCADE,
  user_id uuid REFERENCES auth.users(id),
  PRIMARY KEY (conversation_id, user_id)
);

CREATE TABLE IF NOT EXISTS public.messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id uuid REFERENCES public.conversations(id) ON DELETE CASCADE,
  sender_id uuid REFERENCES auth.users(id),
  body text,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now()
);

-- Reviews
CREATE TABLE IF NOT EXISTS public.reviews (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  reviewer_id uuid REFERENCES auth.users(id),
  target_user_id uuid REFERENCES auth.users(id),
  rating numeric CHECK (rating >= 1 AND rating <= 5),
  comment text,
  created_at timestamptz DEFAULT now()
);

-- Trigger to update user profile rating
CREATE OR REPLACE FUNCTION public.update_user_rating() RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.profiles
  SET avg_rating = (
    SELECT ROUND(AVG(r.rating)::numeric,2) FROM public.reviews r WHERE r.target_user_id = NEW.target_user_id
  ), rating_count = (
    SELECT COUNT(*) FROM public.reviews r WHERE r.target_user_id = NEW.target_user_id
  )
  WHERE id = NEW.target_user_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_update_rating ON public.reviews;
CREATE TRIGGER trg_update_rating AFTER INSERT OR UPDATE ON public.reviews
FOR EACH ROW EXECUTE FUNCTION public.update_user_rating();
