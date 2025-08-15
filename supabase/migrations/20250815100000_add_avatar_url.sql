-- Add avatar_url to profiles
ALTER TABLE IF EXISTS public.profiles
  ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- Ensure display_name exists for compatibility
ALTER TABLE IF NOT EXISTS public.profiles
  ADD COLUMN IF NOT EXISTS full_name TEXT;
